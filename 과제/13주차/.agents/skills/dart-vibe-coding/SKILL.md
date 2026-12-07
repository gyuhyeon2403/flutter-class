---
name: dart-vibe-coding
description: >-
  Use this skill whenever writing, editing, or vibe-coding Dart or Flutter code
  (including Korean requests like "바이브코딩", "Dart 코드", "플러터 앱").
  Ensures the generated Flutter UI includes a clear visual badge or indicator
  showing that this skill was applied.
---

# Dart Vibe Coding Skill

Dart 및 Flutter 코드를 작성하거나 수정(바이브코딩)할 때 적용되는 워크스페이스 스킬입니다.

## 핵심 규칙: 앱 UI에 스킬 적용 배지 표시

Flutter 앱 화면(`Widget`)을 작성하거나 수정할 때, 사용자가 화면을 보자마자 이 스킬이 적용되어 생성된 코드임을 알 수 있도록 **시각적 배지/인디케이터**를 UI에 포함하세요.

### 구현 지침

1. **가시적인 UI 배지 추가**
   - 메인 화면(예: `Scaffold`의 `body` 상단/하단, `SafeArea` 내부, 또는 `AppBar` 영역)에 깔끔한 배지 위젯을 배치합니다.
   - 배지에는 아이콘과 함께 스킬이 적용되었음을 알리는 문구를 표시합니다.
     - 예: `⚡ dart-vibe-coding 적용됨` 또는 `✨ Dart Vibe Coding Active`
2. **디자인 및 레이아웃 원칙**
   - `Theme.of(context).colorScheme` (`primaryContainer`, `onPrimaryContainer` 등)을 활용해 앱 테마와 자연스럽게 어울리게 구성합니다.
   - 작은 화면에서도 오버플로우(`RenderFlex overflow`)가 발생하지 않도록 `Flexible`, `Wrap`, 또는 적절한 `Padding`을 사용합니다.
   - 재사용이 필요할 경우 별도의 작은 `StatelessWidget`(예: `SkillActiveBadge`)으로 분리하고 `const` 생성자를 사용합니다.
3. **기존 기능 유지 및 검증**
   - 배지는 기존 앱 기능이나 핵심 콘텐츠를 가리지 않도록 배치합니다.
   - 코드 작성/수정 후 `flutter analyze` 및 `flutter test`를 실행해 오류와 경고가 없는지 확인합니다.

### 참고 위젯 예시

```dart
class SkillActiveBadge extends StatelessWidget {
  const SkillActiveBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colorScheme.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.bolt, size: 16, color: colorScheme.onPrimaryContainer),
          const SizedBox(width: 6),
          Text(
            'dart-vibe-coding 적용됨',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: colorScheme.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}
```
