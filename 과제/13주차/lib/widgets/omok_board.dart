import 'package:flutter/material.dart';

import 'package:week13_app/omok/omok_game.dart';

/// Interactive 15x15 wooden Omok board rendered with [CustomPainter].
class OmokBoard extends StatelessWidget {
  const OmokBoard({
    super.key,
    required this.game,
    required this.onTapIntersection,
    this.enabled = true,
  });

  final OmokGame game;
  final ValueChanged<BoardPoint> onTapIntersection;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final boardPixelSize = constraints.biggest.shortestSide;
          final cellSize = boardPixelSize / OmokGame.boardSize;

          return GestureDetector(
            key: const Key('omok-board-gesture'),
            behavior: HitTestBehavior.opaque,
            onTapUp: enabled
                ? (details) {
                    final col = ((details.localPosition.dx - cellSize / 2) /
                            cellSize)
                        .round()
                        .clamp(0, OmokGame.boardSize - 1);
                    final row = ((details.localPosition.dy - cellSize / 2) /
                            cellSize)
                        .round()
                        .clamp(0, OmokGame.boardSize - 1);
                    onTapIntersection(BoardPoint(row, col));
                  }
                : null,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFFDEB668),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFF7B5329),
                  width: 2.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.16),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: CustomPaint(
                size: Size.square(boardPixelSize),
                painter: _OmokBoardPainter(
                  board: [
                    for (var r = 0; r < OmokGame.boardSize; r++)
                      [
                        for (var c = 0; c < OmokGame.boardSize; c++)
                          game.stoneAt(r, c),
                      ],
                  ],
                  lastMove: game.lastMove,
                  winningLine: game.winningLine,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _OmokBoardPainter extends CustomPainter {
  _OmokBoardPainter({
    required this.board,
    required this.lastMove,
    required this.winningLine,
  });

  static const List<BoardPoint> _starPoints = [
    BoardPoint(3, 3),
    BoardPoint(3, 11),
    BoardPoint(7, 7),
    BoardPoint(11, 3),
    BoardPoint(11, 11),
  ];

  final List<List<Stone?>> board;
  final OmokMove? lastMove;
  final List<BoardPoint> winningLine;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final cellSize = side / OmokGame.boardSize;
    final halfCell = cellSize / 2;

    final gridPaint = Paint()
      ..color = const Color(0xFF4F361C)
      ..strokeWidth = 1.0;

    final start = halfCell;
    final end = side - halfCell;

    for (var i = 0; i < OmokGame.boardSize; i++) {
      final pos = halfCell + i * cellSize;
      canvas.drawLine(Offset(start, pos), Offset(end, pos), gridPaint);
      canvas.drawLine(Offset(pos, start), Offset(pos, end), gridPaint);
    }

    // Draw traditional star points (화점).
    final starPaint = Paint()..color = const Color(0xFF4F361C);
    final starRadius = (cellSize * 0.11).clamp(2.0, 4.0);
    for (final point in _starPoints) {
      final center = Offset(
        halfCell + point.col * cellSize,
        halfCell + point.row * cellSize,
      );
      canvas.drawCircle(center, starRadius, starPaint);
    }

    // Draw winning line connector underneath winning stones' highlight.
    if (winningLine.length >= OmokGame.winLength) {
      final first = winningLine.first;
      final last = winningLine.last;
      final winLinePaint = Paint()
        ..color = const Color(0xFFE53935).withValues(alpha: 0.75)
        ..strokeWidth = (cellSize * 0.16).clamp(3.0, 6.0)
        ..strokeCap = StrokeCap.round;

      canvas.drawLine(
        Offset(halfCell + first.col * cellSize, halfCell + first.row * cellSize),
        Offset(halfCell + last.col * cellSize, halfCell + last.row * cellSize),
        winLinePaint,
      );
    }

    final winningSet = winningLine.toSet();
    final stoneRadius = cellSize * 0.43;

    for (var r = 0; r < OmokGame.boardSize; r++) {
      for (var c = 0; c < OmokGame.boardSize; c++) {
        final stone = board[r][c];
        if (stone == null) continue;

        final center = Offset(halfCell + c * cellSize, halfCell + r * cellSize);
        _drawStone(canvas, center, stoneRadius, stone);

        final point = BoardPoint(r, c);
        if (winningSet.contains(point)) {
          final ringPaint = Paint()
            ..color = const Color(0xFFE53935)
            ..style = PaintingStyle.stroke
            ..strokeWidth = (cellSize * 0.09).clamp(2.0, 3.5);
          canvas.drawCircle(center, stoneRadius * 0.92, ringPaint);
        } else if (lastMove?.point == point) {
          final markerPaint = Paint()
            ..color = stone == Stone.black
                ? const Color(0xFFFFD54F)
                : const Color(0xFFD32F2F);
          canvas.drawCircle(center, stoneRadius * 0.24, markerPaint);
        }
      }
    }
  }

  void _drawStone(Canvas canvas, Offset center, double radius, Stone stone) {
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.28)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.2);
    canvas.drawCircle(
      center.translate(radius * 0.08, radius * 0.12),
      radius,
      shadowPaint,
    );

    final rect = Rect.fromCircle(center: center, radius: radius);
    final gradient = stone == Stone.black
        ? const RadialGradient(
            center: Alignment(-0.32, -0.32),
            radius: 0.9,
            colors: [Color(0xFF616161), Color(0xFF212121), Color(0xFF0A0A0A)],
          )
        : const RadialGradient(
            center: Alignment(-0.32, -0.32),
            radius: 0.9,
            colors: [Color(0xFFFFFFFF), Color(0xFFF3F1EC), Color(0xFFD5D0C5)],
          );

    final stonePaint = Paint()..shader = gradient.createShader(rect);
    canvas.drawCircle(center, radius, stonePaint);

    if (stone == Stone.white) {
      final borderPaint = Paint()
        ..color = const Color(0xFF9E988D)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8;
      canvas.drawCircle(center, radius, borderPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _OmokBoardPainter oldDelegate) => true;
}
