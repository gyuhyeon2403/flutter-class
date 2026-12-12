import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:week14_app/logic/minesweeper_game.dart';
import 'package:week14_app/models/minesweeper_models.dart';

void main() {
  group('MinesweeperGame', () {
    test('초기 상태는 ready이며 난이도 설정과 일치한다', () {
      final game = MinesweeperGame(difficulty: Difficulty.beginner);

      expect(game.status, GameStatus.ready);
      expect(game.rows, 9);
      expect(game.columns, 9);
      expect(game.mineCount, 10);
      expect(game.remainingMines, 10);
    });

    test('첫 클릭 위치와 인접 칸은 지뢰가 배치되지 않는다', () {
      final game = MinesweeperGame(
        difficulty: Difficulty.beginner,
        random: Random(42),
      );

      game.revealCell(4, 4);

      expect(game.status, GameStatus.playing);
      expect(game.cellAt(4, 4).hasMine, isFalse);
      expect(game.cellAt(4, 4).isRevealed, isTrue);

      for (var dr = -1; dr <= 1; dr++) {
        for (var dc = -1; dc <= 1; dc++) {
          expect(game.cellAt(4 + dr, 4 + dc).hasMine, isFalse);
        }
      }
    });

    test('깃발을 꽂고 해제하면 남은 지뢰 수가 갱신된다', () {
      final game = MinesweeperGame(difficulty: Difficulty.beginner);

      game.toggleFlag(0, 0);
      expect(game.cellAt(0, 0).isFlagged, isTrue);
      expect(game.flagCount, 1);
      expect(game.remainingMines, 9);

      // 깃발이 꽂힌 칸은 revealCell로 열리지 않아야 합니다.
      game.revealCell(0, 0);
      expect(game.cellAt(0, 0).isRevealed, isFalse);

      game.toggleFlag(0, 0);
      expect(game.cellAt(0, 0).isFlagged, isFalse);
      expect(game.remainingMines, 10);
    });

    test('안전한 모든 칸을 열면 승리 상태가 된다', () {
      final game = MinesweeperGame(
        difficulty: Difficulty.beginner,
        random: Random(7),
      );

      game.revealCell(0, 0);

      for (var r = 0; r < game.rows; r++) {
        for (var c = 0; c < game.columns; c++) {
          final cell = game.cellAt(r, c);
          if (!cell.hasMine && !cell.isRevealed) {
            game.revealCell(r, c);
          }
        }
      }

      expect(game.status, GameStatus.won);
      expect(game.isGameOver, isTrue);
      expect(game.remainingMines, 0);
    });

    test('지뢰가 있는 칸을 열면 패배하고 모든 지뢰가 공개된다', () {
      final game = MinesweeperGame(
        difficulty: Difficulty.beginner,
        random: Random(11),
      );

      game.revealCell(0, 0);

      var mineRow = -1;
      var mineCol = -1;
      for (var r = 0; r < game.rows && mineRow == -1; r++) {
        for (var c = 0; c < game.columns; c++) {
          if (game.cellAt(r, c).hasMine) {
            mineRow = r;
            mineCol = c;
            break;
          }
        }
      }

      expect(mineRow, isNot(-1));
      game.revealCell(mineRow, mineCol);

      expect(game.status, GameStatus.lost);
      expect(game.isGameOver, isTrue);
      expect(game.cellAt(mineRow, mineCol).isRevealed, isTrue);
    });

    test('reset 호출 시 지정한 난이도로 초기화된다', () {
      final game = MinesweeperGame(difficulty: Difficulty.beginner);
      game.revealCell(0, 0);

      game.reset(difficulty: Difficulty.intermediate);

      expect(game.difficulty, Difficulty.intermediate);
      expect(game.status, GameStatus.ready);
      expect(game.rows, 16);
      expect(game.columns, 16);
      expect(game.mineCount, 40);
    });

    test('2인 대전에서는 칸을 열 때마다 턴이 넘어가고 깃발은 턴을 유지한다', () {
      final game = MinesweeperGame(
        difficulty: Difficulty.beginner,
        mode: GameMode.twoPlayer,
        random: Random(42),
      );

      expect(game.currentPlayer, Player.player1);

      // 깃발을 꽂아도 턴이 넘어가지 않아야 합니다.
      game.toggleFlag(0, 0);
      expect(game.currentPlayer, Player.player1);

      // 첫 클릭 후 플레이어 1의 점수가 오르고 플레이어 2로 턴이 넘어갑니다.
      game.revealCell(4, 4);
      expect(game.player1Score, greaterThan(0));
      expect(game.currentPlayer, Player.player2);
    });

    test('2인 대전에서 지뢰를 밟으면 상대 플레이어가 승리한다', () {
      final game = MinesweeperGame(
        difficulty: Difficulty.beginner,
        mode: GameMode.twoPlayer,
        random: Random(11),
      );

      game.revealCell(0, 0);
      expect(game.currentPlayer, Player.player2);

      var mineRow = -1;
      var mineCol = -1;
      for (var r = 0; r < game.rows && mineRow == -1; r++) {
        for (var c = 0; c < game.columns; c++) {
          if (game.cellAt(r, c).hasMine) {
            mineRow = r;
            mineCol = c;
            break;
          }
        }
      }

      game.revealCell(mineRow, mineCol);

      expect(game.isGameOver, isTrue);
      expect(game.mineTriggeredBy, Player.player2);
      expect(game.winner, Player.player1);
    });
  });
}
