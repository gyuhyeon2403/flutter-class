import 'dart:async';

import 'package:flutter/material.dart';

import 'package:week13_app/network/omok_network.dart';
import 'package:week13_app/omok/omok_game.dart';
import 'package:week13_app/widgets/omok_board.dart';
import 'package:week13_app/widgets/skill_active_badge.dart';

void main() {
  runApp(const OmokApp());
}

/// Root application widget for the Omok game.
class OmokApp extends StatelessWidget {
  const OmokApp({super.key, this.networkClient});

  /// Optional injected client for testing or swapping to a live WebSocket client.
  final OmokNetworkClient? networkClient;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '오목 게임',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6D4C41),
        ),
      ),
      home: OmokHomePage(networkClient: networkClient),
    );
  }
}

/// Main screen hosting the Omok board, status header, online lobby, and controls.
class OmokHomePage extends StatefulWidget {
  const OmokHomePage({super.key, this.networkClient});

  final OmokNetworkClient? networkClient;

  @override
  State<OmokHomePage> createState() => _OmokHomePageState();
}

class _OmokHomePageState extends State<OmokHomePage> {
  final OmokGame _game = OmokGame();
  final TextEditingController _roomCodeController = TextEditingController();

  late final OmokNetworkClient _networkClient;
  late final bool _ownsNetworkClient;
  StreamSubscription<OmokNetworkEvent>? _networkSub;

  GameMode _mode = GameMode.twoPlayer;
  bool _isAiThinking = false;
  bool _isNetworkBusy = false;
  String? _networkError;
  int _gameGeneration = 0;

  @override
  void initState() {
    super.initState();
    _ownsNetworkClient = widget.networkClient == null;
    _networkClient = widget.networkClient ?? MockOmokNetworkClient();
    _networkSub = _networkClient.events.listen(_handleNetworkEvent);
  }

  @override
  void dispose() {
    _networkSub?.cancel();
    _roomCodeController.dispose();
    if (_ownsNetworkClient) {
      _networkClient.dispose();
    }
    super.dispose();
  }

  bool get _canTapBoard {
    if (_isAiThinking || _game.isGameOver) return false;
    if (_mode == GameMode.vsAi && _game.currentTurn == Stone.white) {
      return false;
    }
    if (_mode == GameMode.online) {
      return _networkClient.state == NetworkConnectionState.connected &&
          _game.currentTurn == _networkClient.localStone;
    }
    return true;
  }

  String get _statusText {
    if (_game.winner != null) {
      return '${_game.winner!.label} 승리!';
    }
    if (_game.isDraw) {
      return '무승부!';
    }
    if (_mode == GameMode.online) {
      switch (_networkClient.state) {
        case NetworkConnectionState.disconnected:
          return '방 입장 필요';
        case NetworkConnectionState.connecting:
          return '서버 연결 중...';
        case NetworkConnectionState.waitingForOpponent:
          return '상대 입장 대기';
        case NetworkConnectionState.connected:
          final mine = _networkClient.localStone;
          if (mine != null && _game.currentTurn != mine) {
            return '상대(${_game.currentTurn.label}) 차례';
          }
          return '내(${_game.currentTurn.label}) 차례';
      }
    }
    if (_isAiThinking) {
      return 'AI(백돌) 생각 중...';
    }
    if (_mode == GameMode.vsAi && _game.currentTurn == Stone.white) {
      return 'AI(백돌) 차례';
    }
    return '${_game.currentTurn.label} 차례';
  }

  Stone get _displayStone => _game.winner ?? _game.currentTurn;

  void _handleNetworkEvent(OmokNetworkEvent event) {
    if (!mounted) return;
    setState(() {
      switch (event.type) {
        case NetworkEventType.roomCreated:
          _networkError = null;
          _game.reset();
        case NetworkEventType.opponentJoined:
          _networkError = null;
          _game.reset();
        case NetworkEventType.moveReceived:
          final point = event.point;
          if (point != null && !_game.isGameOver) {
            if (event.stone == null || event.stone == _game.currentTurn) {
              _game.placeStone(point.row, point.col);
            }
          }
        case NetworkEventType.resetRequested:
          _game.reset();
        case NetworkEventType.opponentLeft:
          _networkError = '상대방이 방을 나갔습니다.';
          _game.reset();
        case NetworkEventType.error:
          _networkError = event.message ?? '네트워크 오류가 발생했습니다.';
      }
    });
  }

  String _formatNetworkError(Object error) {
    if (error is ArgumentError && error.message != null) {
      return error.message.toString();
    }
    if (error is StateError) {
      return error.message;
    }
    return error.toString();
  }

  Future<void> _handleTapIntersection(BoardPoint point) async {
    if (!_canTapBoard) return;

    final currentStone = _game.currentTurn;
    final placed = _game.placeStone(point.row, point.col);
    if (!placed) return;

    setState(() {});

    if (_mode == GameMode.online) {
      try {
        await _networkClient.sendMove(point, currentStone);
      } catch (error) {
        if (!mounted) return;
        setState(() {
          _networkError = _formatNetworkError(error);
        });
      }
      return;
    }

    if (_mode == GameMode.vsAi && !_game.isGameOver) {
      await _triggerAiTurn();
    }
  }

  Future<void> _triggerAiTurn() async {
    final generation = _gameGeneration;
    setState(() {
      _isAiThinking = true;
    });

    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (!mounted || generation != _gameGeneration) return;

    final aiMove = _game.pickAiMove(Stone.white);
    if (aiMove != null) {
      _game.placeStone(aiMove.row, aiMove.col);
    }

    setState(() {
      _isAiThinking = false;
    });
  }

  Future<void> _handleCreateRoom() async {
    if (_isNetworkBusy) return;
    setState(() {
      _isNetworkBusy = true;
      _networkError = null;
    });
    try {
      await _networkClient.createRoom();
    } catch (error) {
      if (mounted) {
        setState(() {
          _networkError = _formatNetworkError(error);
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isNetworkBusy = false;
        });
      }
    }
  }

  Future<void> _handleJoinRoom() async {
    if (_isNetworkBusy) return;
    setState(() {
      _isNetworkBusy = true;
      _networkError = null;
    });
    try {
      await _networkClient.joinRoom(_roomCodeController.text);
    } catch (error) {
      if (mounted) {
        setState(() {
          _networkError = _formatNetworkError(error);
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isNetworkBusy = false;
        });
      }
    }
  }

  Future<void> _handleLeaveRoom() async {
    await _networkClient.disconnect();
    if (!mounted) return;
    setState(() {
      _networkError = null;
      _game.reset();
    });
  }

  void _handleUndo() {
    if (_isAiThinking || _mode == GameMode.online) return;
    setState(() {
      _game.undo(_mode);
    });
  }

  Future<void> _handleReset() async {
    setState(() {
      _gameGeneration++;
      _isAiThinking = false;
      _game.reset();
    });
    if (_mode == GameMode.online &&
        _networkClient.state == NetworkConnectionState.connected) {
      await _networkClient.sendReset();
    }
  }

  void _handleModeChanged(Set<GameMode> selection) {
    final nextMode = selection.first;
    if (nextMode == _mode) return;

    if (_mode == GameMode.online &&
        _networkClient.state != NetworkConnectionState.disconnected) {
      unawaited(_networkClient.disconnect());
    }

    setState(() {
      _mode = nextMode;
      _gameGeneration++;
      _isAiThinking = false;
      _networkError = null;
      _game.reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('오목 게임'),
        centerTitle: false,
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: SkillActiveBadge(),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 10,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: SegmentedButton<GameMode>(
                      segments: [
                        for (final mode in GameMode.values)
                          ButtonSegment<GameMode>(
                            value: mode,
                            label: Text(mode.label),
                            icon: Icon(
                              switch (mode) {
                                GameMode.twoPlayer => Icons.people_outline,
                                GameMode.vsAi => Icons.smart_toy_outlined,
                                GameMode.online => Icons.public,
                              },
                            ),
                          ),
                      ],
                      selected: {_mode},
                      onSelectionChanged: _handleModeChanged,
                    ),
                  ),
                  _StatusChip(
                    stone: _displayStone,
                    isDraw: _game.isDraw,
                    isWinner: _game.winner != null,
                    statusText: _statusText,
                    moveCount: _game.moveCount,
                    colorScheme: colorScheme,
                  ),
                ],
              ),
              if (_mode == GameMode.online) ...[
                const SizedBox(height: 10),
                _OnlineLobbyCard(
                  client: _networkClient,
                  roomCodeController: _roomCodeController,
                  isBusy: _isNetworkBusy,
                  errorMessage: _networkError,
                  onCreateRoom: _handleCreateRoom,
                  onJoinRoom: _handleJoinRoom,
                  onLeaveRoom: _handleLeaveRoom,
                ),
              ],
              const SizedBox(height: 12),
              Expanded(
                child: Center(
                  child: OmokBoard(
                    game: _game,
                    enabled: _canTapBoard,
                    onTapIntersection: _handleTapIntersection,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  FilledButton.tonalIcon(
                    onPressed:
                        !_isAiThinking && _game.canUndo(_mode) ? _handleUndo : null,
                    icon: const Icon(Icons.undo),
                    label: const Text('무르기'),
                  ),
                  FilledButton.icon(
                    onPressed: _handleReset,
                    icon: const Icon(Icons.refresh),
                    label: const Text('새 게임'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnlineLobbyCard extends StatelessWidget {
  const _OnlineLobbyCard({
    required this.client,
    required this.roomCodeController,
    required this.isBusy,
    required this.errorMessage,
    required this.onCreateRoom,
    required this.onJoinRoom,
    required this.onLeaveRoom,
  });

  final OmokNetworkClient client;
  final TextEditingController roomCodeController;
  final bool isBusy;
  final String? errorMessage;
  final VoidCallback onCreateRoom;
  final VoidCallback onJoinRoom;
  final VoidCallback onLeaveRoom;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final state = client.state;
    final isDisconnected = state == NetworkConnectionState.disconnected;

    final statusColor = switch (state) {
      NetworkConnectionState.connected => Colors.green,
      NetworkConnectionState.waitingForOpponent => Colors.amber,
      NetworkConnectionState.connecting => colorScheme.primary,
      NetworkConnectionState.disconnected => colorScheme.outline,
    };

    final summaryText = switch (state) {
      NetworkConnectionState.disconnected =>
        '방 코드를 만들거나 입력해 입장하세요 (${client.isMock ? "Mock 네트워크" : "WebSocket"})',
      NetworkConnectionState.connecting => '네트워크에 연결하는 중...',
      NetworkConnectionState.waitingForOpponent =>
        '방 코드: ${client.roomCode ?? "-"} · 상대방 입장 대기 중',
      NetworkConnectionState.connected =>
        '방 코드: ${client.roomCode ?? "-"} · 내 돌: ${client.localStone?.label ?? "-"} (${client.isMock ? "Mock" : "Live"})',
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: statusColor,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  summaryText,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
              if (!isDisconnected)
                TextButton.icon(
                  onPressed: isBusy ? null : onLeaveRoom,
                  icon: const Icon(Icons.logout, size: 16),
                  label: const Text('나가기'),
                ),
            ],
          ),
          if (isDisconnected) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                FilledButton.tonalIcon(
                  onPressed: isBusy ? null : onCreateRoom,
                  icon: const Icon(Icons.add_circle_outline, size: 18),
                  label: const Text('방 만들기'),
                ),
                SizedBox(
                  width: 150,
                  child: TextField(
                    key: const Key('room-code-field'),
                    controller: roomCodeController,
                    enabled: !isBusy,
                    textCapitalization: TextCapitalization.characters,
                    onSubmitted: isBusy ? null : (_) => onJoinRoom(),
                    decoration: const InputDecoration(
                      isDense: true,
                      hintText: '방 코드 (4자+)',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                    ),
                  ),
                ),
                OutlinedButton(
                  onPressed: isBusy ? null : onJoinRoom,
                  child: const Text('참가'),
                ),
              ],
            ),
          ],
          if (errorMessage != null) ...[
            const SizedBox(height: 6),
            Text(
              errorMessage!,
              style: TextStyle(fontSize: 12, color: colorScheme.error),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.stone,
    required this.isDraw,
    required this.isWinner,
    required this.statusText,
    required this.moveCount,
    required this.colorScheme,
  });

  final Stone stone;
  final bool isDraw;
  final bool isWinner;
  final String statusText;
  final int moveCount;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: isWinner
            ? colorScheme.tertiaryContainer
            : colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!isDraw) ...[
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: stone == Stone.black ? Colors.black : Colors.white,
                border: Border.all(color: Colors.black54, width: 1),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Text(
            statusText,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: isWinner
                  ? colorScheme.onTertiaryContainer
                  : colorScheme.onSurface,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '$moveCount수',
            style: TextStyle(
              fontSize: 12,
              color: isWinner
                  ? colorScheme.onTertiaryContainer.withValues(alpha: 0.8)
                  : colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
