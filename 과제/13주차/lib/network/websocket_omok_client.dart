import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:week13_app/network/omok_network.dart';
import 'package:week13_app/omok/omok_game.dart';

/// Native `dart:io` WebSocket client implementing [OmokNetworkClient].
///
/// Ready to connect to a `ws://` or `wss://` Omok relay server on Windows,
/// Android, iOS, macOS, and Linux without external pub packages.
class WebSocketOmokNetworkClient implements OmokNetworkClient {
  WebSocketOmokNetworkClient({required this.serverUrl});

  final String serverUrl;

  final StreamController<OmokNetworkEvent> _controller =
      StreamController<OmokNetworkEvent>.broadcast();

  WebSocket? _socket;
  StreamSubscription<dynamic>? _subscription;
  Completer<String>? _roomCreatedCompleter;
  Completer<void>? _roomJoinedCompleter;

  NetworkConnectionState _state = NetworkConnectionState.disconnected;
  String? _roomCode;
  Stone? _localStone;
  bool _disposed = false;

  @override
  Stream<OmokNetworkEvent> get events => _controller.stream;

  @override
  NetworkConnectionState get state => _state;

  @override
  String? get roomCode => _roomCode;

  @override
  Stone? get localStone => _localStone;

  @override
  bool get isMock => false;

  @override
  Future<String> createRoom() async {
    await _connectSocket();
    _roomCreatedCompleter = Completer<String>();
    _sendJson({'type': 'create_room'});
    return _roomCreatedCompleter!.future;
  }

  @override
  Future<void> joinRoom(String code) async {
    final normalized = code.trim().toUpperCase();
    if (normalized.length < 4) {
      throw ArgumentError('방 코드는 4자 이상이어야 합니다.');
    }
    await _connectSocket();
    _roomJoinedCompleter = Completer<void>();
    _sendJson({'type': 'join_room', 'roomCode': normalized});
    return _roomJoinedCompleter!.future;
  }

  @override
  Future<void> sendMove(BoardPoint point, Stone stone) async {
    if (_state != NetworkConnectionState.connected || _socket == null) {
      throw StateError('상대방과 연결되어 있지 않습니다.');
    }
    _sendJson({
      'type': 'move',
      'roomCode': _roomCode,
      'row': point.row,
      'col': point.col,
      'stone': stone.name,
    });
  }

  @override
  Future<void> sendReset() async {
    if (_socket == null || _roomCode == null) return;
    _sendJson({'type': 'reset', 'roomCode': _roomCode});
  }

  @override
  Future<void> disconnect() async {
    await _subscription?.cancel();
    _subscription = null;
    await _socket?.close();
    _socket = null;
    _roomCode = null;
    _localStone = null;
    _state = NetworkConnectionState.disconnected;
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    unawaited(disconnect());
    _controller.close();
  }

  Future<void> _connectSocket() async {
    await disconnect();
    _state = NetworkConnectionState.connecting;
    _socket = await WebSocket.connect(serverUrl);
    _subscription = _socket!.listen(
      _handleMessage,
      onError: (Object error) {
        _state = NetworkConnectionState.disconnected;
        _emit(
          OmokNetworkEvent(
            type: NetworkEventType.error,
            message: error.toString(),
          ),
        );
      },
      onDone: () {
        if (_state != NetworkConnectionState.disconnected) {
          _state = NetworkConnectionState.disconnected;
          _emit(const OmokNetworkEvent(type: NetworkEventType.opponentLeft));
        }
      },
    );
  }

  void _sendJson(Map<String, Object?> payload) {
    _socket?.add(jsonEncode(payload));
  }

  void _handleMessage(dynamic raw) {
    if (raw is! String) return;
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) return;

    switch (decoded['type']) {
      case 'room_created':
        final code = decoded['roomCode'] as String? ?? '';
        _roomCode = code;
        _localStone = Stone.black;
        _state = NetworkConnectionState.waitingForOpponent;
        _roomCreatedCompleter?.complete(code);
        _roomCreatedCompleter = null;
        _emit(
          OmokNetworkEvent(
            type: NetworkEventType.roomCreated,
            roomCode: code,
            assignedStone: Stone.black,
          ),
        );
      case 'opponent_joined':
        final code = decoded['roomCode'] as String? ?? _roomCode;
        final stoneName = decoded['stone'] as String?;
        final assigned = stoneName == 'white' ? Stone.white : Stone.black;
        _roomCode = code;
        _localStone ??= assigned;
        _state = NetworkConnectionState.connected;
        _roomJoinedCompleter?.complete();
        _roomJoinedCompleter = null;
        _emit(
          OmokNetworkEvent(
            type: NetworkEventType.opponentJoined,
            roomCode: code,
            assignedStone: _localStone,
          ),
        );
      case 'move':
        final row = decoded['row'] as int?;
        final col = decoded['col'] as int?;
        final stoneName = decoded['stone'] as String?;
        if (row != null && col != null && stoneName != null) {
          final stone = stoneName == 'white' ? Stone.white : Stone.black;
          _emit(
            OmokNetworkEvent(
              type: NetworkEventType.moveReceived,
              point: BoardPoint(row, col),
              stone: stone,
            ),
          );
        }
      case 'reset':
        _emit(
          OmokNetworkEvent(
            type: NetworkEventType.resetRequested,
            roomCode: _roomCode,
          ),
        );
      case 'opponent_left':
        _state = NetworkConnectionState.disconnected;
        _emit(
          OmokNetworkEvent(
            type: NetworkEventType.opponentLeft,
            roomCode: _roomCode,
          ),
        );
      case 'error':
        final msg = decoded['message'] as String? ?? '네트워크 오류가 발생했습니다.';
        _roomCreatedCompleter?.completeError(StateError(msg));
        _roomCreatedCompleter = null;
        _roomJoinedCompleter?.completeError(StateError(msg));
        _roomJoinedCompleter = null;
        _emit(OmokNetworkEvent(type: NetworkEventType.error, message: msg));
    }
  }

  void _emit(OmokNetworkEvent event) {
    if (!_disposed && !_controller.isClosed) {
      _controller.add(event);
    }
  }
}
