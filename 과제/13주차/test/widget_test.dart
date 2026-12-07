import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:week13_app/main.dart';
import 'package:week13_app/network/omok_network.dart';
import 'package:week13_app/omok/omok_game.dart';

void main() {
  group('OmokGame logic', () {
    test('places stones alternately and rejects occupied cells', () {
      final game = OmokGame();

      expect(game.currentTurn, Stone.black);
      expect(game.placeStone(7, 7), isTrue);
      expect(game.stoneAt(7, 7), Stone.black);
      expect(game.currentTurn, Stone.white);

      expect(game.placeStone(7, 7), isFalse);
      expect(game.placeStone(7, 8), isTrue);
      expect(game.stoneAt(7, 8), Stone.white);
      expect(game.moveCount, 2);
    });

    test('detects 5-in-a-row win horizontally and diagonally', () {
      final horizontal = OmokGame();
      for (var c = 0; c < 4; c++) {
        expect(horizontal.placeStone(0, c), isTrue);
        expect(horizontal.placeStone(1, c), isTrue);
      }
      expect(horizontal.placeStone(0, 4), isTrue);
      expect(horizontal.winner, Stone.black);
      expect(horizontal.isGameOver, isTrue);
      expect(horizontal.winningLine.length, 5);
      expect(horizontal.placeStone(2, 0), isFalse);

      final diagonal = OmokGame();
      for (var i = 0; i < 4; i++) {
        expect(diagonal.placeStone(i, i), isTrue);
        expect(diagonal.placeStone(i, i + 1), isTrue);
      }
      expect(diagonal.placeStone(4, 4), isTrue);
      expect(diagonal.winner, Stone.black);
      expect(diagonal.winningLine.length, 5);
    });

    test('undo reverts 1 move in 2P mode, 2 in AI mode, and disables in online',
        () {
      final twoP = OmokGame();
      twoP.placeStone(7, 7);
      twoP.placeStone(7, 8);
      expect(twoP.undo(GameMode.twoPlayer), isTrue);
      expect(twoP.moveCount, 1);
      expect(twoP.currentTurn, Stone.white);

      final vsAi = OmokGame();
      vsAi.placeStone(7, 7);
      vsAi.placeStone(7, 8);
      expect(vsAi.undo(GameMode.vsAi), isTrue);
      expect(vsAi.moveCount, 0);
      expect(vsAi.currentTurn, Stone.black);

      final online = OmokGame();
      online.placeStone(7, 7);
      expect(online.canUndo(GameMode.online), isFalse);
      expect(online.undo(GameMode.online), isFalse);
    });

    test('AI blocks opponent 4-in-a-row and takes winning move', () {
      final blockGame = OmokGame();
      blockGame.placeStone(7, 3);
      blockGame.placeStone(0, 0);
      blockGame.placeStone(7, 4);
      blockGame.placeStone(0, 1);
      blockGame.placeStone(7, 5);
      blockGame.placeStone(0, 2);
      blockGame.placeStone(7, 6);

      final blockMove = blockGame.pickAiMove(Stone.white);
      expect(blockMove, anyOf(const BoardPoint(7, 2), const BoardPoint(7, 7)));

      final winGame = OmokGame();
      winGame.placeStone(0, 0);
      winGame.placeStone(5, 3);
      winGame.placeStone(0, 1);
      winGame.placeStone(5, 4);
      winGame.placeStone(0, 2);
      winGame.placeStone(5, 5);
      winGame.placeStone(1, 0);
      winGame.placeStone(5, 6);
      winGame.placeStone(2, 0);

      final winMove = winGame.pickAiMove(Stone.white);
      expect(winMove, anyOf(const BoardPoint(5, 2), const BoardPoint(5, 7)));
    });
  });

  group('MockOmokNetworkClient', () {
    test('relays room creation, join, moves, and reset between two clients',
        () async {
      final relay = MockOmokRelay();
      final host = MockOmokNetworkClient(
        relay: relay,
        autoSimulateOpponent: false,
        simulatedLatency: const Duration(milliseconds: 10),
      );
      final guest = MockOmokNetworkClient(
        relay: relay,
        autoSimulateOpponent: false,
        simulatedLatency: const Duration(milliseconds: 10),
      );

      final hostEvents = <OmokNetworkEvent>[];
      final guestEvents = <OmokNetworkEvent>[];
      final hostSub = host.events.listen(hostEvents.add);
      final guestSub = guest.events.listen(guestEvents.add);

      final roomCode = await host.createRoom();
      expect(roomCode.length, 4);
      expect(host.state, NetworkConnectionState.waitingForOpponent);

      await guest.joinRoom(roomCode);
      expect(host.state, NetworkConnectionState.connected);
      expect(guest.state, NetworkConnectionState.connected);
      expect(host.localStone, Stone.black);
      expect(guest.localStone, Stone.white);

      await host.sendMove(const BoardPoint(7, 7), Stone.black);
      await Future<void>.delayed(const Duration(milliseconds: 30));

      expect(
        guestEvents.any(
          (e) =>
              e.type == NetworkEventType.moveReceived &&
              e.point == const BoardPoint(7, 7) &&
              e.stone == Stone.black,
        ),
        isTrue,
      );

      await guest.sendReset();
      await Future<void>.delayed(const Duration(milliseconds: 30));

      expect(
        hostEvents.any((e) => e.type == NetworkEventType.resetRequested),
        isTrue,
      );

      await hostSub.cancel();
      await guestSub.cancel();
      host.dispose();
      guest.dispose();
    });

    test('validates short room code on join', () async {
      final client = MockOmokNetworkClient(
        simulatedLatency: const Duration(milliseconds: 10),
      );
      expect(
        () => client.joinRoom('12'),
        throwsArgumentError,
      );
      client.dispose();
    });
  });

  group('OmokApp widget tests', () {
    testWidgets('shows skill badge, places stones on tap, and supports undo/reset',
        (WidgetTester tester) async {
      await tester.pumpWidget(const OmokApp());

      expect(find.text('오목 게임'), findsOneWidget);
      expect(find.text('dart-vibe-coding 적용됨'), findsOneWidget);
      expect(find.text('흑돌 차례'), findsOneWidget);
      expect(find.text('0수'), findsOneWidget);

      final boardFinder = find.byKey(const Key('omok-board-gesture'));
      expect(boardFinder, findsOneWidget);

      final center = tester.getCenter(boardFinder);
      await tester.tapAt(center);
      await tester.pump();

      expect(find.text('백돌 차례'), findsOneWidget);
      expect(find.text('1수'), findsOneWidget);

      await tester.tap(find.text('무르기'));
      await tester.pump();

      expect(find.text('흑돌 차례'), findsOneWidget);
      expect(find.text('0수'), findsOneWidget);

      await tester.tapAt(center);
      await tester.pump();
      expect(find.text('1수'), findsOneWidget);

      await tester.tap(find.text('새 게임'));
      await tester.pump();
      expect(find.text('0수'), findsOneWidget);
    });

    testWidgets('AI mode responds with white stone after black plays',
        (WidgetTester tester) async {
      await tester.pumpWidget(const OmokApp());

      await tester.tap(find.text('AI 대전'));
      await tester.pump();

      final boardFinder = find.byKey(const Key('omok-board-gesture'));
      await tester.tapAt(tester.getCenter(boardFinder));
      await tester.pump();

      expect(find.text('AI(백돌) 생각 중...'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('흑돌 차례'), findsOneWidget);
      expect(find.text('2수'), findsOneWidget);
    });

    testWidgets('online mode creates mock room, exchanges moves, and leaves',
        (WidgetTester tester) async {
      final mockClient = MockOmokNetworkClient(
        simulatedLatency: const Duration(milliseconds: 50),
      );
      addTearDown(mockClient.dispose);

      await tester.pumpWidget(OmokApp(networkClient: mockClient));

      await tester.tap(find.text('온라인'));
      await tester.pump();

      expect(find.text('방 만들기'), findsOneWidget);
      expect(find.text('참가'), findsOneWidget);

      await tester.tap(find.text('방 만들기'));
      await tester.pump(const Duration(milliseconds: 80));
      expect(find.textContaining('상대방 입장 대기 중'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 120));
      expect(find.textContaining('내 돌: 흑돌'), findsOneWidget);
      expect(find.text('내(흑돌) 차례'), findsOneWidget);

      final boardFinder = find.byKey(const Key('omok-board-gesture'));
      await tester.tapAt(tester.getCenter(boardFinder));
      await tester.pump();
      expect(find.text('1수'), findsOneWidget);
      expect(find.text('상대(백돌) 차례'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 80));
      expect(find.text('2수'), findsOneWidget);
      expect(find.text('내(흑돌) 차례'), findsOneWidget);

      await tester.tap(find.text('나가기'));
      await tester.pump();
      expect(find.text('방 만들기'), findsOneWidget);
      expect(find.text('0수'), findsOneWidget);
    });

    testWidgets(
        'online mode joins room by code, formats short code errors, and fits 360x640 mobile',
        (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final mockClient = MockOmokNetworkClient(
        simulatedLatency: const Duration(milliseconds: 50),
      );
      addTearDown(mockClient.dispose);

      await tester.pumpWidget(OmokApp(networkClient: mockClient));
      expect(find.text('dart-vibe-coding 적용됨'), findsOneWidget);

      await tester.tap(find.text('온라인'));
      await tester.pump();

      await tester.enterText(find.byKey(const Key('room-code-field')), '12');
      await tester.tap(find.text('참가'));
      await tester.pump();
      expect(find.text('방 코드는 4자 이상이어야 합니다.'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('room-code-field')), 'demo');
      await tester.tap(find.text('참가'));
      await tester.pump(const Duration(milliseconds: 80));

      expect(find.textContaining('방 코드: DEMO'), findsOneWidget);
      expect(find.textContaining('내 돌: 백돌'), findsOneWidget);

      // Simulated host opens with black at center after latency.
      await tester.pump(const Duration(milliseconds: 80));
      expect(find.text('1수'), findsOneWidget);
      expect(find.text('내(백돌) 차례'), findsOneWidget);
    });
  });
}
