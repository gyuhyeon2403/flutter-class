---
name: post-implementation-review
description: >-
  Use this skill after implementing or modifying code for any user request in
  this workspace. Enforces mandatory post-implementation inspection, skill
  compliance verification, and file-backed iteration tracking in
  .agents/review_log.md until zero issues remain.
---

# Post-Implementation Review Skill

구현 작업 후 **완전히 문제가 없을 때까지 검수·개선을 반복**하고, 그 진행 상태를 파일(`.agents/review_log.md`)에 영속적으로 기록하는 검수 스킬입니다.

## 필수 검수 절차

1. **검수 회차 기록 준비**
   - `.agents/review_log.md`를 읽어 현재 작업의 누적 검수 횟수를 확인하거나 새 작업 섹션을 시작합니다.
   - 검수를 실행할 때마다 파일에 회차 번호(`1차`, `2차`, ...), 점검 대상, 발동한 스킬 목록, 남은 개선 항목 수를 기록합니다.

2. **검수 체크리스트 점검**
   - **요구사항 충족**: 사용자의 요청 기능이 빠짐없이 정확히 동작하는지 확인합니다.
   - **발동 스킬 준수**: 이번 작업 중 발동한 스킬(예: `dart-vibe-coding`의 UI 배지, 레이아웃 오버플로우 방지 등)의 모든 지침을 충족하는지 점검합니다.
   - **정적 분석 및 테스트**: `flutter analyze`와 `flutter test`를 실행해 경고·오류·누락된 테스트 케이스가 없는지 확인합니다.
   - **UI/예외 처리 품질**: 좁은 화면(예: 360×640) 오버플로우 여부, 사용자 친화적 오류 메시지, 엣지 케이스를 점검합니다.

3. **남은 개선 항목 기록 및 반복**
   - 발견된 개선 항목을 `.agents/review_log.md`에 구체적으로 기록하고 **남은 개선 항목 수(`N개`)**를 명시합니다.
   - `N > 0`이면 모든 항목을 수정한 뒤 `.agents/review_log.md`의 다음 검수 회차로 넘어가 **2단계부터 다시 검수**합니다.
   - `N == 0`이고 `flutter analyze`·`flutter test`가 모두 통과한 경우에만 검수를 완료(`PASS`)로 기록하고 사용자에게 보고합니다.
