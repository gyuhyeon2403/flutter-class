import 'dart:async';
import 'dart:math';

import 'package:week13_app/omok/omok_game.dart';

/// Connection lifecycle states for an online Omok match.
enum NetworkConnectionState {
  disconnected,
  connecting,
  waitingForOpponent,
  connected,
}

/// Event types emitted by [OmokNetworkClient].
enum NetworkEventType {
  roomCreated,
  opponentJoined,
  moveReceived,
  resetRequested,
  opponentLeft,
  error,
}

/// Event delivered asynchronously from the network transport layer.
class OmokNetworkEvent {
  const OmokNetworkEvent({
    required this.type,
    this.roomCode,
    this.assignedStone,
    this.point,
    this.stone,
    this.message,
  });

  final NetworkEventType type;
  final String? roomCode;
  final Stone? assignedStone;
  final BoardPoint? point;
  final Stone? stone;
  final String? message;
}

/// Abstract transport interface for online 1:1 Omok rooms.
abstract class OmokNetworkClient {
  Stream<OmokNetworkEvent> get events;
  NetworkConnectionState get state;
  String? get roomCode;
  Stone? get localStone;
  bool get isMock;

  Future<String> createRoom();
  Future<void> joinRoom(String code);
  Future<void> sendMove(BoardPoint point, Stone stone);
  Future<void> sendReset();
  Future<void> disconnect();
  void dispose();
}

/// In-memory room relay used to simulate server-hosted 1:1 matches locally.
class MockOmokRelay {
  final Map<String, _MockRoom> _rooms = {};
  final Random _random = Random();

  String allocateRoomCode() {
    for (var i = 0; i < 20; i++) {
      final code = (1000 + _random.nextInt(9000)).toString();
      if (!_rooms.containsKey(code)) {
        return code;
      }
    }
    return DateTime.now().millisecondsSinceEpoch.toString().substring(9);
  }
}

class _MockRoom {
  _MockRoom({
    required this.code,
    required this.host,
  });

  final String code;
  final MockOmokNetworkClient host;
  MockOmokNetworkClient? guest;
  bool hasSimulatedOpponent = false;
  final OmokGame simulatedBoard = OmokGame();
}

/// Mock implementation of [OmokNetworkClient] that runs without a backend server.
///
/// Supports both:
/// - Real two-client communication when two instances share a [MockOmokRelay].
/// - Single-device simulated online opponent when [autoSimulateOpponent] is true.
class MockOmokNetworkClient implements OmokNetworkClient {
  MockOmokNetworkClient({
    MockOmokRelay? relay,
    this.autoSimulateOpponent = true,
    this.simulatedLatency = const Duration(milliseconds: 220),
  }) : _relay = relay ?? MockOmokRelay();

  final MockOmokRelay _relay;
  final bool autoSimulateOpponent;
  final Duration simulatedLatency;

  final StreamController<OmokNetworkEvent> _controller =
      StreamController<OmokNetworkEvent>.broadcast();

  NetworkConnectionState _state = NetworkConnectionState.disconnected;
  String? _roomCode;
  Stone? _localStone;
  Timer? _pendingTimer;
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
  bool get isMock => true;

  @override
  Future<String> createRoom() async {
    _ensureNotDisposed();
    await disconnect();

    _state = NetworkConnectionState.connecting;
    await Future<void>.delayed(simulatedLatency);
    _ensureNotDisposed();

    final code = _relay.allocateRoomCode();
    final room = _MockRoom(code: code, host: this);
    _relay._rooms[code] = room;

    _roomCode = code;
    _localStone = Stone.black;
    _state = NetworkConnectionState.waitingForOpponent;

    _emit(
      OmokNetworkEvent(
        type: NetworkEventType.roomCreated,
        roomCode: code,
        assignedStone: Stone.black,
      ),
    );

    if (autoSimulateOpponent) {
      _pendingTimer = Timer(simulatedLatency * 2, () {
        if (_disposed || _roomCode != code) return;
        final currentRoom = _relay._rooms[code];
        if (currentRoom == null || currentRoom.guest != null) return;

        currentRoom.hasSimulatedOpponent = true;
        _state = NetworkConnectionState.connected;
        _emit(
          OmokNetworkEvent(
            type: NetworkEventType.opponentJoined,
            roomCode: code,
            assignedStone: Stone.black,
          ),
        );
      });
    }

    return code;
  }

  @override
  Future<void> joinRoom(String code) async {
    _ensureNotDisposed();
    final normalized = code.trim().toUpperCase();
    if (normalized.length < 4) {
      throw ArgumentError('방 코드는 4자 이상이어야 합니다.');
    }

    await disconnect();
    _state = NetworkConnectionState.connecting;
    await Future<void>.delayed(simulatedLatency);
    _ensureNotDisposed();

    final existing = _relay._rooms[normalized];
    if (existing != null) {
      if (existing.guest != null || existing.hasSimulatedOpponent) {
        _state = NetworkConnectionState.disconnected;
        throw StateError('이미 대전이 진행 중인 방입니다.');
      }
      existing.guest = this;
      _roomCode = normalized;
      _localStone = Stone.white;
      _state = NetworkConnectionState.connected;

      existing.host._pendingTimer?.cancel();
      existing.host._state = NetworkConnectionState.connected;
      existing.host._emit(
        OmokNetworkEvent(
          type: NetworkEventType.opponentJoined,
          roomCode: normalized,
          assignedStone: Stone.black,
        ),
      );
      _emit(
        OmokNetworkEvent(
          type: NetworkEventType.opponentJoined,
          roomCode: normalized,
          assignedStone: Stone.white,
        ),
      );
      return;
    }

    if (!autoSimulateOpponent) {
      _state = NetworkConnectionState.disconnected;
      throw StateError('방 코드($normalized)를 찾을 수 없습니다.');
    }

    // Create a simulated host room so a single user can test joining any code.
    final simulatedHost = MockOmokNetworkClient(
      relay: _relay,
      autoSimulateOpponent: false,
      simulatedLatency: simulatedLatency,
    );
    final room = _MockRoom(code: normalized, host: simulatedHost)
      ..guest = this
      ..hasSimulatedOpponent = true;
    _relay._rooms[normalized] = room;

    _roomCode = normalized;
    _localStone = Stone.white;
    _state = NetworkConnectionState.connected;
    _emit(
      OmokNetworkEvent(
        type: NetworkEventType.opponentJoined,
        roomCode: normalized,
        assignedStone: Stone.white,
      ),
    );

    // Simulated host opens with black near the center after a brief delay.
    _pendingTimer = Timer(simulatedLatency, () {
      if (_disposed || _roomCode != normalized) return;
      const opening = BoardPoint(7, 7);
      room.simulatedBoard.placeStone(opening.row, opening.col);
      _emit(
        const OmokNetworkEvent(
          type: NetworkEventType.moveReceived,
          point: opening,
          stone: Stone.black,
        ),
      );
    });
  }

  @override
  Future<void> sendMove(BoardPoint point, Stone stone) async {
    _ensureNotDisposed();
    final code = _roomCode;
    if (_state != NetworkConnectionState.connected || code == null) {
      throw StateError('상대방과 연결되어 있지 않습니다.');
    }
    final room = _relay._rooms[code];
    if (room == null) return;

    if (room.hasSimulatedOpponent) {
      room.simulatedBoard.placeStone(point.row, point.col);
      if (room.simulatedBoard.isGameOver) return;

      final opponentStone = stone.opponent;
      _pendingTimer?.cancel();
      _pendingTimer = Timer(simulatedLatency, () {
        if (_disposed || _roomCode != code) return;
        final reply = room.simulatedBoard.pickAiMove(opponentStone);
        if (reply == null) return;
        room.simulatedBoard.placeStone(reply.row, reply.col);
        _emit(
          OmokNetworkEvent(
            type: NetworkEventType.moveReceived,
            point: reply,
            stone: opponentStone,
          ),
        );
      });
      return;
    }

    final peer = room.host == this ? room.guest : room.host;
    if (peer == null) return;
    await Future<void>.delayed(simulatedLatency);
    if (_disposed || _roomCode != code) return;
    peer._emit(
      OmokNetworkEvent(
        type: NetworkEventType.moveReceived,
        point: point,
        stone: stone,
      ),
    );
  }

  @override
  Future<void> sendReset() async {
    _ensureNotDisposed();
    final code = _roomCode;
    if (code == null) return;
    final room = _relay._rooms[code];
    if (room == null) return;

    _pendingTimer?.cancel();
    if (room.hasSimulatedOpponent) {
      room.simulatedBoard.reset();
      if (_localStone == Stone.white) {
        _pendingTimer = Timer(simulatedLatency, () {
          if (_disposed || _roomCode != code) return;
          const opening = BoardPoint(7, 7);
          room.simulatedBoard.placeStone(opening.row, opening.col);
          _emit(
            const OmokNetworkEvent(
              type: NetworkEventType.moveReceived,
              point: opening,
              stone: Stone.black,
            ),
          );
        });
      }
      return;
    }

    final peer = room.host == this ? room.guest : room.host;
    if (peer == null) return;
    await Future<void>.delayed(simulatedLatency);
    if (_disposed || _roomCode != code) return;
    peer._emit(
      OmokNetworkEvent(
        type: NetworkEventType.resetRequested,
        roomCode: code,
      ),
    );
  }

  @override
  Future<void> disconnect() async {
    _pendingTimer?.cancel();
    _pendingTimer = null;

    final code = _roomCode;
    _roomCode = null;
    _localStone = null;
    _state = NetworkConnectionState.disconnected;

    if (code != null) {
      final room = _relay._rooms[code];
      if (room != null) {
        if (room.hasSimulatedOpponent) {
          _relay._rooms.remove(code);
        } else {
          final peer = room.host == this ? room.guest : room.host;
          _relay._rooms.remove(code);
          if (peer != null && !peer._disposed) {
            peer._roomCode = null;
            peer._localStone = null;
            peer._state = NetworkConnectionState.disconnected;
            peer._emit(
              OmokNetworkEvent(
                type: NetworkEventType.opponentLeft,
                roomCode: code,
              ),
            );
          }
        }
      }
    }
  }

  @override
  void dispose() {
    if (_disposed) return;
    _pendingTimer?.cancel();
    unawaited(disconnect());
    _disposed = true;
    _controller.close();
  }

  void _emit(OmokNetworkEvent event) {
    if (!_disposed && !_controller.isClosed) {
      _controller.add(event);
    }
  }

  void _ensureNotDisposed() {
    if (_disposed) {
      throw StateError('MockOmokNetworkClient has been disposed.');
    }
  }
}
