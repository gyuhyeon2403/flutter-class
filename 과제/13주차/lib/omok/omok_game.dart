import 'dart:math';

/// The stone color on the Omok board.
enum Stone {
  black,
  white;

  /// Returns the opposite stone color.
  Stone get opponent => this == Stone.black ? Stone.white : Stone.black;

  /// Human-readable Korean label for this stone.
  String get label => this == Stone.black ? '흑돌' : '백돌';
}

/// Supported Omok play modes.
enum GameMode {
  twoPlayer('2인 대전'),
  vsAi('AI 대전'),
  online('온라인');

  const GameMode(this.label);

  /// Display label for UI controls.
  final String label;
}

/// Immutable board intersection coordinate.
class BoardPoint {
  const BoardPoint(this.row, this.col);

  final int row;
  final int col;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BoardPoint && row == other.row && col == other.col;

  @override
  int get hashCode => Object.hash(row, col);

  @override
  String toString() => 'BoardPoint($row, $col)';
}

/// A single move recorded in game history.
class OmokMove {
  const OmokMove(this.point, this.stone);

  final BoardPoint point;
  final Stone stone;
}

/// Core 15x15 Omok game state, win detection, undo, and heuristic AI.
class OmokGame {
  OmokGame()
      : _board = List.generate(
          boardSize,
          (_) => List<Stone?>.filled(boardSize, null),
        );

  static const int boardSize = 15;
  static const int winLength = 5;

  static const List<(int, int)> _directions = [
    (0, 1), // horizontal
    (1, 0), // vertical
    (1, 1), // diagonal \
    (1, -1), // anti-diagonal /
  ];

  final List<List<Stone?>> _board;
  final List<OmokMove> _history = [];

  Stone _currentTurn = Stone.black;
  Stone? _winner;
  bool _isDraw = false;
  List<BoardPoint> _winningLine = const [];

  /// The stone whose turn it currently is.
  Stone get currentTurn => _currentTurn;

  /// Winning stone if the game has a winner, otherwise `null`.
  Stone? get winner => _winner;

  /// Whether the board is full with no winner.
  bool get isDraw => _isDraw;

  /// Whether the game has ended in a win or a draw.
  bool get isGameOver => _winner != null || _isDraw;

  /// Ordered coordinates of the winning line, or empty if no winner yet.
  List<BoardPoint> get winningLine => List.unmodifiable(_winningLine);

  /// Read-only view of move history.
  List<OmokMove> get history => List.unmodifiable(_history);

  /// Total moves played so far.
  int get moveCount => _history.length;

  /// Most recent move, or `null` before any stone is placed.
  OmokMove? get lastMove => _history.isEmpty ? null : _history.last;

  /// Returns the stone at ([row], [col]), or `null` if empty or out of bounds.
  Stone? stoneAt(int row, int col) {
    if (!_inBounds(row, col)) return null;
    return _board[row][col];
  }

  /// Whether undo is currently available for [mode].
  bool canUndo(GameMode mode) {
    if (mode == GameMode.online || _history.isEmpty) return false;
    if (mode == GameMode.vsAi &&
        _history.length == 1 &&
        _history.last.stone == Stone.white) {
      return false;
    }
    return true;
  }

  /// Places the current player's stone at ([row], [col]).
  ///
  /// Returns `true` if the move was valid and applied.
  bool placeStone(int row, int col) {
    if (isGameOver || !_inBounds(row, col) || _board[row][col] != null) {
      return false;
    }

    final stone = _currentTurn;
    _board[row][col] = stone;
    _history.add(OmokMove(BoardPoint(row, col), stone));

    final line = _findWinningLine(row, col, stone);
    if (line.length >= winLength) {
      _winner = stone;
      _winningLine = line;
      return true;
    }

    if (_history.length == boardSize * boardSize) {
      _isDraw = true;
      return true;
    }

    _currentTurn = stone.opponent;
    return true;
  }

  /// Undoes the most recent turn according to [mode].
  ///
  /// In [GameMode.vsAi], undoes both the AI's response and the player's
  /// preceding move when the last move was made by white.
  bool undo(GameMode mode) {
    if (!canUndo(mode)) return false;

    var steps = 1;
    if (mode == GameMode.vsAi &&
        _history.last.stone == Stone.white &&
        _history.length >= 2) {
      steps = 2;
    }

    for (var i = 0; i < steps; i++) {
      final removed = _history.removeLast();
      _board[removed.point.row][removed.point.col] = null;
    }

    _winner = null;
    _isDraw = false;
    _winningLine = const [];
    _currentTurn =
        _history.isEmpty ? Stone.black : _history.last.stone.opponent;
    return true;
  }

  /// Resets the board for a new game.
  void reset() {
    for (var r = 0; r < boardSize; r++) {
      _board[r].fillRange(0, boardSize, null);
    }
    _history.clear();
    _currentTurn = Stone.black;
    _winner = null;
    _isDraw = false;
    _winningLine = const [];
  }

  /// Picks a strong heuristic move for [aiStone], or `null` if board is full.
  BoardPoint? pickAiMove(Stone aiStone) {
    if (isGameOver) return null;
    if (_history.isEmpty) {
      return const BoardPoint(boardSize ~/ 2, boardSize ~/ 2);
    }

    final candidates = _candidatePoints();
    if (candidates.isEmpty) return null;

    // 1. Immediate win for AI.
    for (final point in candidates) {
      if (_wouldWin(point.row, point.col, aiStone)) {
        return point;
      }
    }

    // 2. Immediate block against opponent's winning move.
    final opponent = aiStone.opponent;
    for (final point in candidates) {
      if (_wouldWin(point.row, point.col, opponent)) {
        return point;
      }
    }

    // 3. Score remaining candidates by attack + defense line patterns.
    BoardPoint bestPoint = candidates.first;
    var bestScore = -1;

    for (final point in candidates) {
      final attackScore = _evaluatePoint(point.row, point.col, aiStone);
      final defenseScore = _evaluatePoint(point.row, point.col, opponent);
      final centerBias =
          14 - ((point.row - 7).abs() + (point.col - 7).abs());
      final totalScore = (attackScore * 11) ~/ 10 + defenseScore + centerBias;

      if (totalScore > bestScore) {
        bestScore = totalScore;
        bestPoint = point;
      }
    }

    return bestPoint;
  }

  bool _inBounds(int row, int col) =>
      row >= 0 && row < boardSize && col >= 0 && col < boardSize;

  List<BoardPoint> _findWinningLine(int row, int col, Stone stone) {
    for (final (dr, dc) in _directions) {
      final backward = <BoardPoint>[];
      var r = row - dr;
      var c = col - dc;
      while (_inBounds(r, c) && _board[r][c] == stone) {
        backward.add(BoardPoint(r, c));
        r -= dr;
        c -= dc;
      }

      final forward = <BoardPoint>[];
      r = row + dr;
      c = col + dc;
      while (_inBounds(r, c) && _board[r][c] == stone) {
        forward.add(BoardPoint(r, c));
        r += dr;
        c += dc;
      }

      final line = <BoardPoint>[
        ...backward.reversed,
        BoardPoint(row, col),
        ...forward,
      ];
      if (line.length >= winLength) {
        return line;
      }
    }
    return const [];
  }

  bool _wouldWin(int row, int col, Stone stone) {
    _board[row][col] = stone;
    final wins = _findWinningLine(row, col, stone).length >= winLength;
    _board[row][col] = null;
    return wins;
  }

  List<BoardPoint> _candidatePoints() {
    final visited = List.generate(
      boardSize,
      (_) => List<bool>.filled(boardSize, false),
    );
    final result = <BoardPoint>[];

    for (final move in _history) {
      final minR = max(0, move.point.row - 2);
      final maxR = min(boardSize - 1, move.point.row + 2);
      final minC = max(0, move.point.col - 2);
      final maxC = min(boardSize - 1, move.point.col + 2);

      for (var r = minR; r <= maxR; r++) {
        for (var c = minC; c <= maxC; c++) {
          if (!visited[r][c] && _board[r][c] == null) {
            visited[r][c] = true;
            result.add(BoardPoint(r, c));
          }
        }
      }
    }

    return result;
  }

  int _evaluatePoint(int row, int col, Stone stone) {
    var score = 0;

    for (final (dr, dc) in _directions) {
      var count = 1;
      var openEnds = 0;

      var r = row + dr;
      var c = col + dc;
      while (_inBounds(r, c) && _board[r][c] == stone) {
        count++;
        r += dr;
        c += dc;
      }
      if (_inBounds(r, c) && _board[r][c] == null) {
        openEnds++;
      }

      r = row - dr;
      c = col - dc;
      while (_inBounds(r, c) && _board[r][c] == stone) {
        count++;
        r -= dr;
        c -= dc;
      }
      if (_inBounds(r, c) && _board[r][c] == null) {
        openEnds++;
      }

      score += _patternScore(count, openEnds);
    }

    return score;
  }

  int _patternScore(int count, int openEnds) {
    if (count >= 5) return 100000;
    if (openEnds == 0) return 0;

    return switch ((count, openEnds)) {
      (4, 2) => 20000,
      (4, 1) => 3500,
      (3, 2) => 2500,
      (3, 1) => 300,
      (2, 2) => 180,
      (2, 1) => 40,
      (1, 2) => 15,
      _ => 5,
    };
  }
}
