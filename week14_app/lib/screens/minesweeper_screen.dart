import 'dart:async';

import 'package:flutter/material.dart';

import 'package:week14_app/logic/minesweeper_game.dart';
import 'package:week14_app/models/minesweeper_models.dart';
import 'package:week14_app/widgets/cell_tile.dart';

/// 지뢰찾기 게임의 메인 화면 위젯입니다.
class MinesweeperScreen extends StatefulWidget {
  /// [MinesweeperScreen] 인스턴스를 생성합니다.
  const MinesweeperScreen({super.key});

  @override
  State<MinesweeperScreen> createState() => _MinesweeperScreenState();
}

class _MinesweeperScreenState extends State<MinesweeperScreen> {
  final MinesweeperGame _game = MinesweeperGame();
  InteractionMode _interactionMode = InteractionMode.reveal;
  Timer? _timer;
  int _elapsedSeconds = 0;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimerIfNeeded() {
    if (_timer != null || _game.status != GameStatus.playing) {
      return;
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) {
        return;
      }
      if (_game.status == GameStatus.playing) {
        setState(() {
          _elapsedSeconds++;
        });
      } else {
        _stopTimer();
      }
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void _resetGame({Difficulty? difficulty, GameMode? mode}) {
    _stopTimer();
    setState(() {
      _game.reset(difficulty: difficulty, mode: mode);
      _elapsedSeconds = 0;
      _interactionMode = InteractionMode.reveal;
    });
  }

  void _handleCellTap(int row, int col) {
    setState(() {
      if (_interactionMode == InteractionMode.flag) {
        _game.toggleFlag(row, col);
      } else {
        _game.revealCell(row, col);
      }

      if (_game.status == GameStatus.playing) {
        _startTimerIfNeeded();
      } else if (_game.isGameOver) {
        _stopTimer();
      }
    });
  }

  void _handleFlagToggle(int row, int col) {
    setState(() {
      _game.toggleFlag(row, col);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('지뢰찾기'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _resetGame,
            tooltip: '새 게임',
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _GameModeSelector(
                selected: _game.mode,
                onChanged: (mode) => _resetGame(mode: mode),
              ),
              const SizedBox(height: 10),
              _DifficultySelector(
                selected: _game.difficulty,
                onChanged: (difficulty) => _resetGame(difficulty: difficulty),
              ),
              const SizedBox(height: 10),
              _StatusHeader(
                remainingMines: _game.remainingMines,
                elapsedSeconds: _elapsedSeconds,
                status: _game.status,
                onRestart: _resetGame,
              ),
              if (_game.mode == GameMode.twoPlayer) ...[
                const SizedBox(height: 10),
                _TwoPlayerScoreboard(
                  currentPlayer: _game.currentPlayer,
                  player1Score: _game.player1Score,
                  player2Score: _game.player2Score,
                  isGameOver: _game.isGameOver,
                  winner: _game.winner,
                ),
              ],
              const SizedBox(height: 10),
              _ModeSelector(
                mode: _interactionMode,
                onChanged: (mode) {
                  setState(() {
                    _interactionMode = mode;
                  });
                },
              ),
              if (_game.isGameOver) ...[
                const SizedBox(height: 10),
                _ResultBanner(
                  game: _game,
                  elapsedSeconds: _elapsedSeconds,
                  onRestart: _resetGame,
                ),
              ],
              const SizedBox(height: 12),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SingleChildScrollView(
                      child: _BoardGrid(
                        game: _game,
                        onCellTap: _handleCellTap,
                        onFlagToggle: _handleFlagToggle,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GameModeSelector extends StatelessWidget {
  const _GameModeSelector({
    required this.selected,
    required this.onChanged,
  });

  final GameMode selected;
  final ValueChanged<GameMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<GameMode>(
      segments: const [
        ButtonSegment<GameMode>(
          value: GameMode.solo,
          icon: Icon(Icons.person_rounded),
          label: Text('1인 플레이'),
        ),
        ButtonSegment<GameMode>(
          value: GameMode.twoPlayer,
          icon: Icon(Icons.people_rounded),
          label: Text('2인 대전'),
        ),
      ],
      selected: {selected},
      onSelectionChanged: (selection) {
        onChanged(selection.first);
      },
    );
  }
}

class _TwoPlayerScoreboard extends StatelessWidget {
  const _TwoPlayerScoreboard({
    required this.currentPlayer,
    required this.player1Score,
    required this.player2Score,
    required this.isGameOver,
    required this.winner,
  });

  final Player currentPlayer;
  final int player1Score;
  final int player2Score;
  final bool isGameOver;
  final Player? winner;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _PlayerScoreCard(
            player: Player.player1,
            score: player1Score,
            isActive: !isGameOver && currentPlayer == Player.player1,
            isWinner: isGameOver && winner == Player.player1,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            isGameOver ? '종료' : '${currentPlayer.label}\n차례',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Expanded(
          child: _PlayerScoreCard(
            player: Player.player2,
            score: player2Score,
            isActive: !isGameOver && currentPlayer == Player.player2,
            isWinner: isGameOver && winner == Player.player2,
          ),
        ),
      ],
    );
  }
}

class _PlayerScoreCard extends StatelessWidget {
  const _PlayerScoreCard({
    required this.player,
    required this.score,
    required this.isActive,
    required this.isWinner,
  });

  final Player player;
  final int score;
  final bool isActive;
  final bool isWinner;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final highlighted = isActive || isWinner;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: highlighted
            ? colorScheme.primaryContainer
            : colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: highlighted
              ? colorScheme.primary
              : colorScheme.outlineVariant,
          width: highlighted ? 2 : 1,
        ),
      ),
      child: Column(
        children: [
          Text(
            isWinner ? '${player.label} (승리)' : player.label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: highlighted
                  ? colorScheme.onPrimaryContainer
                  : colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '$score칸',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: highlighted
                  ? colorScheme.onPrimaryContainer
                  : colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _DifficultySelector extends StatelessWidget {
  const _DifficultySelector({
    required this.selected,
    required this.onChanged,
  });

  final Difficulty selected;
  final ValueChanged<Difficulty> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<Difficulty>(
      segments: [
        for (final difficulty in Difficulty.values)
          ButtonSegment<Difficulty>(
            value: difficulty,
            label: Text(
              '${difficulty.label} (${difficulty.rows}×${difficulty.columns})',
            ),
          ),
      ],
      selected: {selected},
      onSelectionChanged: (selection) {
        onChanged(selection.first);
      },
    );
  }
}

class _StatusHeader extends StatelessWidget {
  const _StatusHeader({
    required this.remainingMines,
    required this.elapsedSeconds,
    required this.status,
    required this.onRestart,
  });

  final int remainingMines;
  final int elapsedSeconds;
  final GameStatus status;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _InfoBadge(
              icon: Icons.flag_rounded,
              iconColor: colorScheme.error,
              label: '남은 지뢰',
              value: '$remainingMines',
            ),
            FilledButton.tonalIcon(
              onPressed: onRestart,
              icon: Icon(_statusIcon(status)),
              label: const Text('다시 시작'),
            ),
            _InfoBadge(
              icon: Icons.timer_outlined,
              iconColor: colorScheme.primary,
              label: '경과 시간',
              value: '$elapsedSeconds초',
            ),
          ],
        ),
      ),
    );
  }

  IconData _statusIcon(GameStatus status) {
    return switch (status) {
      GameStatus.ready || GameStatus.playing => Icons.sentiment_satisfied_alt,
      GameStatus.won => Icons.emoji_events_rounded,
      GameStatus.lost => Icons.sentiment_very_dissatisfied,
    };
  }
}

class _InfoBadge extends StatelessWidget {
  const _InfoBadge({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: iconColor, size: 20),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: textTheme.labelSmall),
            Text(
              value,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ModeSelector extends StatelessWidget {
  const _ModeSelector({
    required this.mode,
    required this.onChanged,
  });

  final InteractionMode mode;
  final ValueChanged<InteractionMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SegmentedButton<InteractionMode>(
          segments: const [
            ButtonSegment<InteractionMode>(
              value: InteractionMode.reveal,
              icon: Icon(Icons.touch_app_rounded),
              label: Text('열기 모드'),
            ),
            ButtonSegment<InteractionMode>(
              value: InteractionMode.flag,
              icon: Icon(Icons.flag_rounded),
              label: Text('깃발 모드'),
            ),
          ],
          selected: {mode},
          onSelectionChanged: (selection) {
            onChanged(selection.first);
          },
        ),
        const SizedBox(height: 6),
        Text(
          '길게 누르거나 우클릭해도 깃발을 꽂거나 해제할 수 있어요.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _ResultBanner extends StatelessWidget {
  const _ResultBanner({
    required this.game,
    required this.elapsedSeconds,
    required this.onRestart,
  });

  final MinesweeperGame game;
  final int elapsedSeconds;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isPositive =
        game.mode == GameMode.twoPlayer || game.status == GameStatus.won;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: isPositive
            ? colorScheme.primaryContainer
            : colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            isPositive
                ? Icons.celebration_rounded
                : Icons.warning_amber_rounded,
            color: isPositive
                ? colorScheme.onPrimaryContainer
                : colorScheme.onErrorContainer,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _resultMessage(),
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: isPositive
                    ? colorScheme.onPrimaryContainer
                    : colorScheme.onErrorContainer,
              ),
            ),
          ),
          TextButton(
            onPressed: onRestart,
            child: const Text('새 게임'),
          ),
        ],
      ),
    );
  }

  String _resultMessage() {
    if (game.mode == GameMode.solo) {
      return game.status == GameStatus.won
          ? '축하합니다! $elapsedSeconds초 만에 모든 지뢰를 찾았습니다.'
          : '지뢰를 밟았습니다! 다시 도전해 보세요.';
    }

    final triggeredBy = game.mineTriggeredBy;
    final winner = game.winner;
    if (triggeredBy != null && winner != null) {
      return '${triggeredBy.label}님이 지뢰를 밟았습니다! ${winner.label}님 승리!';
    }
    if (winner == null) {
      return '무승부입니다! (${game.player1Score}칸 : ${game.player2Score}칸)';
    }
    return '${winner.label}님 승리! (${game.player1Score}칸 : ${game.player2Score}칸)';
  }
}

class _BoardGrid extends StatelessWidget {
  const _BoardGrid({
    required this.game,
    required this.onCellTap,
    required this.onFlagToggle,
  });

  final MinesweeperGame game;
  final void Function(int row, int col) onCellTap;
  final void Function(int row, int col) onFlagToggle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var r = 0; r < game.rows; r++)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var c = 0; c < game.columns; c++)
                  MinesweeperCellTile(
                    cell: game.cellAt(r, c),
                    isGameOver: game.isGameOver,
                    onTap: () => onCellTap(r, c),
                    onFlagToggle: () => onFlagToggle(r, c),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
