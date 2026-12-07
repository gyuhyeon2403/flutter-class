# 검수 및 반복 개선 기록 (Review Log)

## 작업: 오목 게임 + 네트워크 기능 + 스킬 준수 검수
- **대상 파일**: `lib/main.dart`, `lib/omok/omok_game.dart`, `lib/widgets/omok_board.dart`, `lib/widgets/skill_active_badge.dart`, `lib/network/omok_network.dart`, `lib/network/websocket_omok_client.dart`, `test/widget_test.dart`
- **발동한 스킬**: `dart-vibe-coding`, `post-implementation-review`

### [1차 검수] — 상태: IN_PROGRESS
- **누적 검수 횟수**: 1회
- **남은 개선 항목 수**: 3개
- **확인 결과**:
  - `dart-vibe-coding` 배지(`SkillActiveBadge`)가 `AppBar`에 표시되며 `flutter analyze` / 기존 9개 테스트 통과.
- **발견된 개선 항목 (3개)**:
  1. `lib/main.dart`: 방 코드 검증/네트워크 오류 시 `error.toString()`이 그대로 출력되어 `Invalid argument(s): ...` 같은 내부 접두어가 사용자에게 노출됨 → 사용자 친화적 메시지 포맷 헬퍼(`_formatNetworkError`) 적용 필요.
  2. `lib/main.dart`: 방 코드 입력창(`room-code-field`)에서 키보드 엔터(`onSubmitted`)로 바로 `참가` 실행 불가 → `onSubmitted` 연결 필요.
  3. `test/widget_test.dart`: 좁은 모바일 해상도(360×640)에서 `SkillActiveBadge` 포함 전체 UI 오버플로우 검증과, 방 코드 입력 후 `참가` 및 잘못된 방 코드 오류 메시지 위젯 테스트가 누락됨 → 테스트 보강 필요.

### [2차 검수] — 상태: PASS
- **누적 검수 횟수**: 2회
- **남은 개선 항목 수**: 0개
- **반영된 수정 사항**:
  1. `lib/main.dart`: `_formatNetworkError` 추가 및 `_handleTapIntersection`, `_handleCreateRoom`, `_handleJoinRoom`에 적용해 내부 예외 접두어 제거.
  2. `lib/main.dart`: `room-code-field`에 `onSubmitted` 연결.
  3. `test/widget_test.dart`: `360x640` 모바일 뷰포트 오버플로우 검증, 짧은 방 코드 오류 메시지 및 방 코드(`demo` → `DEMO`) 참가·오프닝 수 수신 테스트 추가.
- **검증 결과**:
  - `dart-vibe-coding` 준수: `SkillActiveBadge` 정상 표시 및 360×640 오버플로우 없음.
  - `flutter analyze`: `No issues found! (ran in 1.2s)`
  - `flutter test`: `10`개 테스트 전체 통과 (`All tests passed!`)
