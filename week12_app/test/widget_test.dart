import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week12_app/main.dart';

void main() {
  testWidgets('5분 퀵 설문 3개 전체 화면 및 인터랙션·내비게이션 통합 테스트', (WidgetTester tester) async {
    // 1. 앱 기동 및 메인 홈 화면(Screen 1) 요소 검증
    await tester.pumpWidget(const QuickSurveyApp());
    await tester.pumpAndSettle();

    expect(find.text('5분 퀵 설문'), findsOneWidget);
    expect(find.text('@ac.kr 인증'), findsOneWidget);
    expect(find.text('보유 20 P'), findsOneWidget);
    expect(find.text('내 설문 등록까지 단 1회 남음!'), findsOneWidget);
    expect(find.text('지금 참여 가능한 설문'), findsOneWidget);
    expect(find.text('+ 내 설문 등록하기 (30P)'), findsOneWidget);

    // 하단 3개 탭 내비게이션 바 렌더링 검증
    expect(find.text('홈'), findsOneWidget);
    expect(find.text('응답 검증'), findsOneWidget);
    expect(find.text('내 설문'), findsOneWidget);

    // 썸네일 뱃지 및 카드 텍스트 검증
    expect(find.text('첨부 이미지'), findsAtLeastNWidgets(1));
    expect(find.text('설문 미리보기'), findsOneWidget);
    expect(find.text('개발자 협업 툴(Slack, Notion) 및 Git 사용 경험 조사'), findsOneWidget);

    // 2. 상단 헤더 '@ac.kr 인증' 배지 탭 -> 모달 다이얼로그 팝업 검증
    await tester.tap(find.text('@ac.kr 인증'));
    await tester.pumpAndSettle();

    expect(find.text('캠퍼스 웹메일 인증 완료'), findsOneWidget);
    expect(find.text('student@university.ac.kr'), findsOneWidget);
    expect(find.text('소프트웨어학부'), findsOneWidget);

    // 다이얼로그 닫기
    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();
    expect(find.text('캠퍼스 웹메일 인증 완료'), findsNothing);

    // 3. 우측 상단 설정(톱니바퀴) 아이콘 탭 -> 설정 바텀시트 팝업 검증
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();

    expect(find.text('앱 설정 및 가이드'), findsOneWidget);
    expect(find.text('새로운 설문 피드 알림'), findsOneWidget);
    expect(find.text('포인트 적립 / 차감 기준'), findsOneWidget);
    expect(find.text('로그아웃'), findsOneWidget);

    // 바텀시트 닫기 (닫기 아이콘 탭)
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();

    // 4. 설문 카드 탭 -> 두 번째 화면 (Screen 2: VerificationScreen) 이동 및 스크린샷 제출 검증
    final firstSurveyCard = find.text('전공생 AI 코딩 툴(Copilot, ChatGPT) 실태 및 만족도 조사');
    expect(firstSurveyCard, findsOneWidget);
    await tester.tap(firstSurveyCard);
    await tester.pumpAndSettle();

    expect(find.text('응답 검증 및 승인'), findsOneWidget);
    expect(find.text('무임승차 차단'), findsOneWidget);
    expect(find.text('지급 대기 10 P'), findsOneWidget);
    expect(find.text('최소 응답 시간 02분 45초 충족 완료'), findsOneWidget);
    expect(find.text('1단계 · 응답 시간 자동 측정'), findsOneWidget);
    expect(find.text('2단계 · 제출 완료 화면 인증'), findsOneWidget);
    expect(find.text('3단계 · 출제자 데이터 검수 승인'), findsOneWidget);

    // '완료 스크린샷 제출하기' CTA 탭 및 스낵바 확인
    final submitButton = find.text('완료 스크린샷 제출하기');
    expect(submitButton, findsOneWidget);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(find.text('스크린샷 접수 완료됨 (승인 대기)'), findsOneWidget);
    expect(find.text('검수 요청이 접수되었습니다. (보통 30분 이내 승인)'), findsOneWidget);

    // 뒤로가기 버튼 탭하여 메인 홈 복귀
    final backButton1 = find.byIcon(Icons.arrow_back_ios_new_rounded);
    expect(backButton1, findsOneWidget);
    await tester.tap(backButton1);
    await tester.pumpAndSettle();

    expect(find.text('5분 퀵 설문'), findsOneWidget);

    // 5. 하단 CTA '+ 내 설문 등록하기 (30P)' 탭 -> 등록 폼 바텀시트 오픈 검증
    final ctaButton = find.text('+ 내 설문 등록하기 (30P)');
    expect(ctaButton, findsOneWidget);
    await tester.tap(ctaButton);
    await tester.pumpAndSettle();

    expect(find.text('내 설문 등록하기'), findsOneWidget);
    expect(find.text('설문 제목'), findsOneWidget);
    expect(find.text('구글 폼 URL'), findsOneWidget);
    expect(find.text('예상 소요 시간'), findsOneWidget);
    expect(find.text('3분'), findsOneWidget);
    expect(find.text('5분'), findsOneWidget);
    expect(find.text('10분'), findsOneWidget);
    expect(find.text('대표 썸네일 이미지 첨부'), findsOneWidget);

    // '30P 차감하고 등록하기' 탭 -> 바텀시트 닫히며 세 번째 화면('내 설문 현황')으로 전환
    final registerSubmitButton = find.text('30P 차감하고 등록하기');
    expect(registerSubmitButton, findsOneWidget);
    await tester.tap(registerSubmitButton);
    await tester.pumpAndSettle();

    // 6. 세 번째 화면('내 설문 현황') 렌더링 및 포인트 승인 상태 변경 검증
    expect(find.text('내 설문 현황'), findsOneWidget);
    expect(find.text('0원 목표 달성'), findsOneWidget);
    expect(find.text('사비 지출 0원 · 목표 30명 수집'), findsOneWidget);
    expect(find.text('27 / 30명'), findsOneWidget);
    expect(find.text('등록 9시간 경과'), findsOneWidget);
    expect(find.text('응답 데이터 확인 및 포인트 승인'), findsOneWidget);
    expect(find.text('응답자 #27'), findsOneWidget);
    expect(find.text('응답자 #28'), findsOneWidget);
    expect(find.text('구글 폼 수집 데이터 확인하기'), findsOneWidget);

    // 응답자 #28의 주황색 '포인트 승인' 버튼 탭 -> 초록색 '승인 완료' 상태로 전환 검증
    final pointApproveBtn = find.text('포인트 승인');
    expect(pointApproveBtn, findsOneWidget);
    await tester.ensureVisible(pointApproveBtn);
    await tester.pumpAndSettle();
    await tester.tap(pointApproveBtn);
    await tester.pumpAndSettle();

    // '포인트 승인' 버튼이 사라지고 '승인 완료' 뱃지로 갱신되었는지 확인
    expect(find.text('포인트 승인'), findsNothing);
    expect(find.text('승인 완료'), findsAtLeastNWidgets(2));

    // 7. 하단 탭 바('홈', '응답 검증', '내 설문') 탭 전환 검증
    // 홈 탭 탭 -> 홈 화면으로 즉시 전환
    await tester.tap(find.text('홈'));
    await tester.pumpAndSettle();
    expect(find.text('5분 퀵 설문'), findsOneWidget);

    // 응답 검증 탭 탭 -> 응답 검증 화면으로 즉시 전환
    await tester.tap(find.text('응답 검증'));
    await tester.pumpAndSettle();
    expect(find.text('응답 검증 및 승인'), findsOneWidget);

    // 내 설문 탭 탭 -> 내 설문 현황 화면으로 즉시 전환
    await tester.tap(find.text('내 설문'));
    await tester.pumpAndSettle();
    expect(find.text('내 설문 현황'), findsOneWidget);
  });
}
