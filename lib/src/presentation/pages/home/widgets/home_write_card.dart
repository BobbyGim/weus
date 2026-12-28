import "package:lucide_icons_flutter/lucide_icons_600.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";

/// 홈에서 QT·PBS를 나란히 놓는 카드 하나: 위에 아이콘 타일과 상태, 아래에 이름과 한 줄 설명. 카드 전체를 누를 수 있다.
/// 아이콘은 QT·PBS를 구분하는 것이라 늘 그대로이고, [done]일 때만 오른쪽 위에 체크가 나온다 (안 쓴 날은 비움).
class HomeWriteCard extends StatelessWidget {
  const HomeWriteCard({
    super.key,
    required this.icon,
    required this.label,
    required this.caption,
    required this.done,
    required this.onTap,
  });

  final IconData icon;

  final String label;

  final String caption;

  final bool done;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final text = Theme.of(context).textTheme;

    // 회색 홈 바탕 위의 흰 카드, 옅은 그림자로 살짝 띄운다.
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadow.card,
      ),
      child: Material(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Icon(icon, size: 24, color: scheme.primary),
                    ),

                    const Spacer(),

                    if (done)
                      // 글자 없이 체크만. 스크린 리더에는 "완료"로 읽힌다.
                      Icon(
                        LucideIcons600.circleCheck,
                        size: 22,
                        color: scheme.primary,
                        semanticLabel: "완료",
                      ),
                  ],
                ),

                const SizedBox(height: AppSpacing.md),

                Text(
                  label,
                  style: text.titleSmall!.copyWith(fontWeight: FontWeight.w700),
                ),

                const SizedBox(height: 2),

                Text(
                  caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall!.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
