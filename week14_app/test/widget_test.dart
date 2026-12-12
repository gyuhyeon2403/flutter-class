import 'package:flutter_test/flutter_test.dart';

import 'package:week14_app/main.dart';

void main() {
  testWidgets('지뢰찾기 초기 화면이 한국어로 표시된다', (WidgetTester tester) async {
    await tester.pumpWidget(const MinesweeperApp());

    expect(find.text('지뢰찾기'), findsOneWidget);
    expect(find.text('남은 지뢰'), findsOneWidget);
    expect(find.text('경과 시간'), findsOneWidget);
    expect(find.text('다시 시작'), findsOneWidget);
    expect(find.text('열기 모드'), findsOneWidget);
    expect(find.text('깃발 모드'), findsOneWidget);
    expect(find.text('초급 (9×9)'), findsOneWidget);
    expect(find.text('중급 (16×16)'), findsOneWidget);
    expect(find.text('고급 (16×30)'), findsOneWidget);
    expect(find.text('1인 플레이'), findsOneWidget);
    expect(find.text('2인 대전'), findsOneWidget);
  });

  testWidgets('2인 대전 모드로 전환하면 플레이어 점수판이 표시된다', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MinesweeperApp());

    await tester.tap(find.text('2인 대전'));
    await tester.pump();

    expect(find.text('플레이어 1'), findsOneWidget);
    expect(find.text('플레이어 2'), findsOneWidget);
    expect(find.text('0칸'), findsNWidgets(2));
  });

  testWidgets('난이도를 중급으로 변경하면 남은 지뢰 수가 40으로 갱신된다', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MinesweeperApp());

    expect(find.text('10'), findsOneWidget);

    await tester.tap(find.text('중급 (16×16)'));
    await tester.pump();

    expect(find.text('40'), findsOneWidget);
  });
}
