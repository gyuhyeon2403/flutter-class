import 'dart:collection';
import 'dart:math';

import 'package:week14_app/models/minesweeper_models.dart';

/// 순수 Dart로 구현된 지뢰찾기 게임 엔진입니다.
///
/// 보드 초기화, 첫 클릭 안전 보장, 0칸 연쇄 열기(flood fill),
/// 인접 깃발 기반 빠른 열기(chord), 1인/2인 대전 승패 판정을 담당합니다.
class MinesweeperGame {
  /// 지정된 [difficulty], [mode]와 선택적 난수 생성기 [random]으로 게임을 초기화합니다.
  MinesweeperGame({
    Difficulty difficulty = Difficulty.beginner,
    GameMode mode = GameMode.solo,
    Random? random,
  }) : _difficulty = difficulty,
       _mode = mode,
       _random = random ?? Random() {
    _initializeBoard();
  }

  Difficulty _difficulty;
  GameMode _mode;
  final Random _random;
  late List<List<MinesweeperCell>> _board;
  GameStatus _status = GameStatus.ready;
  int _revealedSafeCount = 0;
  int _flagCount = 0;
  Player _currentPlayer = Player.player1;
  int _player1Score = 0;
  int _player2Score = 0;
  Player? _winner;
  Player? _mineTriggeredBy;

  /// 현재 선택된 게임 난이도입니다.
  Difficulty get difficulty => _difficulty;

  /// 현재 선택된 게임 모드(1인/2인)입니다.
  GameMode get mode => _mode;

  /// 현재 게임 진행 상태입니다.
  GameStatus get status => _status;

  /// 현재 보드의 행 수입니다.
  int get rows => _difficulty.rows;

  /// 현재 보드의 열 수입니다.
  int get columns => _difficulty.columns;

  /// 현재 보드의 총 지뢰 개수입니다.
  int get mineCount => _difficulty.mineCount;

  /// 현재 보드에 꽂혀 있는 깃발 개수입니다.
  int get flagCount => _flagCount;

  /// 지뢰 개수에서 깃발 개수를 뺀 남은 예상 지뢰 수입니다.
  int get remainingMines => mineCount - _flagCount;

  /// 2인 대전 모드에서 현재 차례인 플레이어입니다.
  Player get currentPlayer => _currentPlayer;

  /// 2인 대전 모드에서 플레이어 1이 연 안전 칸 수입니다.
  int get player1Score => _player1Score;

  /// 2인 대전 모드에서 플레이어 2가 연 안전 칸 수입니다.
  int get player2Score => _player2Score;

  /// 2인 대전 모드에서 승리한 플레이어입니다. 무승부이거나 1인 모드면 `null`입니다.
  Player? get winner => _winner;

  /// 2인 대전 모드에서 지뢰를 밟아 패배한 플레이어입니다.
  Player? get mineTriggeredBy => _mineTriggeredBy;

  /// 게임이 종료(승리 또는 패배)되었는지 여부입니다.
  bool get isGameOver =>
      _status == GameStatus.won || _status == GameStatus.lost;

  /// 지정된 [row], [col] 위치의 칸 상태를 반환합니다.
  MinesweeperCell cellAt(int row, int col) => _board[row][col];

  /// 새 게임을 시작합니다.
  ///
  /// [difficulty]나 [mode]를 전달하면 해당 설정으로 변경하여 보드를 초기화합니다.
  void reset({Difficulty? difficulty, GameMode? mode}) {
    if (difficulty != null) {
      _difficulty = difficulty;
    }
    if (mode != null) {
      _mode = mode;
    }
    _initializeBoard();
  }

  /// 지정된 [row], [col] 위치의 칸을 엽니다.
  ///
  /// 첫 클릭 시에는 해당 위치(및 여유 공간이 있을 경우 인접 8칸)에
  /// 지뢰가 배치되지 않도록 보드를 생성합니다.
  /// 이미 열린 숫자 칸을 다시 누르면 인접 깃발 수가 일치할 때 주변 칸을 엽니다.
  /// 2인 대전 모드에서는 실제로 칸이 열렸을 때만 상대 플레이어로 턴이 넘어갑니다.
  void revealCell(int row, int col) {
    if (!_isInBounds(row, col) || isGameOver) {
      return;
    }

    final cell = _board[row][col];
    if (cell.isFlagged) {
      return;
    }

    if (_status == GameStatus.ready) {
      _placeMinesSafely(safeRow: row, safeCol: col);
      _status = GameStatus.playing;
    }

    final openedCount = cell.isRevealed
        ? _chordReveal(row, col)
        : _openSingleOrFlood(row, col);

    if (openedCount > 0 && _mode == GameStatus.twoPlayer && !isGameOver) {
      _currentPlayer = _currentPlayer.opponent;
    }
  }

  /// 지정된 [row], [col] 위치의 칸에 깃발을 꽂거나 해제합니다.
  ///
  /// 2인 대전 모드에서도 깃발 조작은 턴을 넘기지 않습니다.
  void toggleFlag(int row, int col) {
    if (!_isInBounds(row, col) || isGameOver) {
      return;
    }

    final cell = _board[row][col];
    if (cell.isRevealed) {
      return;
    }

    final nextFlagged = !cell.isFlagged;
    _board[row][col] = cell.copyWith(isFlagged: nextFlagged);
    _flagCount += nextFlagged ? 1 : -1;
  }

  void _initializeBoard() {
    _board = List.generate(
      rows,
      (_) => List.generate(columns, (_) => const MinesweeperCell()),
    );
    _status = GameStatus.ready;
    _revealedSafeCount = 0;
    _flagCount = 0;
    _currentPlayer = Player.player1;
    _player1Score = 0;
    _player2Score = 0;
    _winner = null;
    _mineTriggeredBy = null;
  }

  void _placeMinesSafely({required int safeRow, required int safeCol}) {
    final totalCells = rows * columns;
    final excluded = <(int, int)>{};

    // 첫 클릭 주변 8칸까지 안전 구역으로 두어도 지뢰를 모두 배치할 수 있으면 제외합니다.
    final preferSafeZone = totalCells - 9 >= mineCount;
    if (preferSafeZone) {
      for (var dr = -1; dr <= 1; dr++) {
        for (var dc = -1; dc <= 1; dc++) {
          final nr = safeRow + dr;
          final nc = safeCol + dc;
          if (_isInBounds(nr, nc)) {
            excluded.add((nr, nc));
          }
        }
      }
    } else {
      excluded.add((safeRow, safeCol));
    }

    final candidates = <(int, int)>[];
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < columns; c++) {
        if (!excluded.contains((r, c))) {
          candidates.add((r, c));
        }
      }
    }

    candidates.shuffle(_random);

    for (var i = 0; i < mineCount; i++) {
      final (r, c) = candidates[i];
      _board[r][c] = _board[r][c].copyWith(hasMine: true);
    }

    _computeAdjacentMineCounts();
  }

  void _computeAdjacentMineCounts() {
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < columns; c++) {
        if (_board[r][c].hasMine) {
          continue;
        }
        var count = 0;
        for (final (nr, nc) in _neighbors(r, c)) {
          if (_board[nr][nc].hasMine) {
            count++;
          }
        }
        _board[r][c] = _board[r][c].copyWith(adjacentMines: count);
      }
    }
  }

  int _chordReveal(int row, int col) {
    final center = _board[row][col];
    if (center.adjacentMines == 0) {
      return 0;
    }

    var adjacentFlags = 0;
    for (final (nr, nc) in _neighbors(row, col)) {
      if (_board[nr][nc].isFlagged) {
        adjacentFlags++;
      }
    }

    if (adjacentFlags != center.adjacentMines) {
      return 0;
    }

    var totalOpened = 0;
    for (final (nr, nc) in _neighbors(row, col)) {
      if (isGameOver) {
        break;
      }
      final neighbor = _board[nr][nc];
      if (!neighbor.isRevealed && !neighbor.isFlagged) {
        totalOpened += _openSingleOrFlood(nr, nc);
      }
    }
    return totalOpened;
  }

  int _openSingleOrFlood(int startRow, int startCol) {
    final startCell = _board[startRow][startCol];
    if (startCell.isRevealed || startCell.isFlagged) {
      return 0;
    }

    if (startCell.hasMine) {
      _revealAllMines(explodedRow: startRow, explodedCol: startCol);
      _status = GameStatus.lost;
      if (_mode == GameStatus.twoPlayer) {
        _mineTriggeredBy = _currentPlayer;
        _winner = _currentPlayer.opponent;
      }
      return 1;
    }

    var newlyOpened = 0;
    final queue = Queue<(int, int)>()..add((startRow, startCol));

    while (queue.isNotEmpty) {
      final (r, c) = queue.removeFirst();
      final current = _board[r][c];
      if (current.isRevealed || current.isFlagged || current.hasMine) {
        continue;
      }

      _board[r][c] = current.copyWith(isRevealed: true);
      _revealedSafeCount++;
      newlyOpened++;

      if (current.adjacentMines == 0) {
        for (final (nr, nc) in _neighbors(r, c)) {
          final neighbor = _board[nr][nc];
          if (!neighbor.isRevealed && !neighbor.isFlagged && !neighbor.hasMine) {
            queue.add((nr, nc));
          }
        }
      }
    }

    if (_mode == GameStatus.twoPlayer) {
      if (_currentPlayer == Player.player1) {
        _player1Score += newlyOpened;
      } else {
        _player2Score += newlyOpened;
      }
    }

    _checkWinCondition();
    return newlyOpened;
  }

  void _revealAllMines({required int explodedRow, required int explodedCol}) {
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < columns; c++) {
        final cell = _board[r][c];
        if (cell.hasMine) {
          _board[r][c] = cell.copyWith(isRevealed: true);
        }
      }
    }
    _board[explodedRow][explodedCol] = _board[explodedRow][explodedCol].copyWith(
      isRevealed: true,
    );
  }

  void _checkWinCondition() {
    final totalSafeCells = rows * columns - mineCount;
    if (_revealedSafeCount < totalSafeCells) {
      return;
    }

    _status = GameStatus.won;
    if (_mode == GameStatus.twoPlayer) {
      if (_player1Score > _player2Score) {
        _winner = Player.player1;
      } else if (_player2Score > _player1Score) {
        _winner = Player.player2;
      } else {
        _winner = null;
      }
    }

    // 승리 시 남아 있는 모든 지뢰 칸에 자동으로 깃발을 표시합니다.
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < columns; c++) {
        final cell = _board[r][c];
        if (cell.hasMine && !cell.isFlagged) {
          _board[r][c] = cell.copyWith(isFlagged: true);
          _flagCount++;
        }
      }
    }
  }

  Iterable<(int, int)> _neighbors(int row, int col) sync* {
    for (var dr = -1; dr <= 1; dr++) {
      for (var dc = -1; dc <= 1; dc++) {
        if (dr == 0 && dc == 0) {
          continue;
        }
        final nr = row + dr;
        final nc = col + dc;
        if (_isInBounds(nr, nc)) {
          yield (nr, nc);
        }
      }
    }
  }

  bool _isInBounds(int row, int col) =>
      row >= 0 && row < rows && col >= 0 && col < columns;
}
