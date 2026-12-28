import "package:lucide_icons_flutter/lucide_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";

/// QT·PBS 작성 화면 맨 아래 양쪽의 이전·다음 화살표 버튼. 첫 칸이면([onPrev]가 null) 이전은 꺼진 채로 있다.
/// 다음 칸으로 가는 게 아니면(기도 시작, 저장) [nextLabel]을 주어 화살표 대신 글자로 보인다.
class DevotionStepButtons extends StatelessWidget {
  const DevotionStepButtons({
    super.key,
    required this.onPrev,
    required this.onNext,
    this.nextLabel,
  });

  final VoidCallback? onPrev;

  final VoidCallback? onNext;

  final String? nextLabel;

  @override
  Widget build(BuildContext context) {
    final label = nextLabel;

    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: onPrev,
            child: const Icon(
              LucideIcons.chevronLeft,
              size: 24,
              semanticLabel: "이전",
            ),
          ),
        ),

        const SizedBox(width: AppSpacing.sm),

        Expanded(
          child: FilledButton(
            onPressed: onNext,
            child: label == null
                ? const Icon(
                    LucideIcons.chevronRight,
                    size: 24,
                    semanticLabel: "다음",
                  )
                : Text(label),
          ),
        ),
      ],
    );
  }
}
