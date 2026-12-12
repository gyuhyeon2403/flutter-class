import 'package:flutter/material.dart';

import 'package:week14_app/models/minesweeper_models.dart';

/// 지뢰찾기 보드의 개별 칸을 렌더링하는 위젯입니다.
class MinesweeperCellTile extends StatelessWidget {
  /// [MinesweeperCellTile] 인스턴스를 생성합니다.
  const MinesweeperCellTile({
    required this.cell,
    required this.isGameOver,
    required this.onTap,
    required this.onFlagToggle,
    this.size = 34,
    super.key,
  });

  /// 표시할 칸의 상태 모델입니다.
  final MinesweeperCell cell;

  /// 게임이 종료되었는지 여부입니다.
  final bool isGameOver;

  /// 칸을 짧게 탭했을 때 호출되는 콜백입니다.
  final VoidCallback onTap;

  /// 칸을 길게 누르거나 우클릭하여 깃발을 전환할 때 호출되는 콜백입니다.
  final VoidCallback onFlagToggle;

  /// 정사각형 칸의 한 변 길이(논리 픽셀)입니다.
  final double size;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      onLongPress: onFlagToggle,
      onSecondaryTap: onFlagToggle,
      child: Container(
        width: size,
        height: size,
        margin: const EdgeInsets.all(1),
        decoration: BoxDecoration(
          color: _backgroundColor(colorScheme),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: cell.isRevealed
                ? colorScheme.outlineVariant.withValues(alpha: 0.6)
                : colorScheme.outline.withValues(alpha: 0.5),
          ),
        ),
        alignment: Alignment.center,
        child: _buildContent(colorScheme),
      ),
    );
  }

  Color _backgroundColor(ColorScheme colorScheme) {
    if (!cell.isRevealed) {
      return cell.isFlagged
          ? colorScheme.secondaryContainer
          : colorScheme.surfaceContainerHighest;
    }
    if (cell.hasMine) {
      return colorScheme.errorContainer;
    }
    return colorScheme.surface;
  }

  Widget? _buildContent(ColorScheme colorScheme) {
    if (!cell.isRevealed) {
      if (cell.isFlagged) {
        return Icon(
          Icons.flag_rounded,
          size: size * 0.58,
          color: colorScheme.error,
        );
      }
      return null;
    }

    if (cell.hasMine) {
      return Icon(
        Icons.brightness_7_rounded,
        size: size * 0.62,
        color: colorScheme.onErrorContainer,
      );
    }

    if (cell.adjacentMines == 0) {
      return null;
    }

    return Text(
      '${cell.adjacentMines}',
      style: TextStyle(
        fontSize: size * 0.5,
        fontWeight: FontWeight.bold,
        color: _numberColor(cell.adjacentMines, colorScheme),
      ),
    );
  }

  Color _numberColor(int count, ColorScheme colorScheme) {
    return switch (count) {
      1 => Colors.blue.shade700,
      2 => Colors.green.shade700,
      3 => Colors.red.shade700,
      4 => Colors.indigo.shade800,
      5 => Colors.brown.shade700,
      6 => Colors.teal.shade700,
      7 => Colors.black87,
      _ => colorScheme.onSurfaceVariant,
    };
  }
}
