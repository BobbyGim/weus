import "package:lucide_icons_flutter/lucide_icons_600.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";

/// 홈의 이번 주 PBS 카드: 아이콘, 본문 범위, 그 아래 옅은 기간. 따로 제목은 두지 않는다.
/// 보여 주기만 하고 누르는 동작은 없다.
class HomePbsWeek extends StatelessWidget {
  const HomePbsWeek({super.key, required this.passage, required this.period});

  /// "창세기 1:1-31". 불러오는 중이면 null.
  final String? passage;

  /// "12월 21일 ~ 12월 27일". 불러오는 중이면 null.
  final String? period;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadow.card,
      ),
      child: Row(
        spacing: AppSpacing.md,
        children: [
          // QT·PBS 카드와 같은 아이콘 타일.
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(
              LucideIcons600.bookMarked,
              size: 24,
              color: scheme.primary,
            ),
          ),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 불러오는 중(null)이면 같은 크기의 보이지 않는 글자 뒤에 회색 막대를 깔아
                // 줄 높이가 그대로이고, 다 불러와도 카드 높이가 바뀌지 않는다.
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: passage == null
                        ? scheme.surfaceContainer
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Text(
                    passage ?? "창세기 1:1-31",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleSmall!.copyWith(
                      fontWeight: FontWeight.w700,
                      color: passage == null ? Colors.transparent : null,
                    ),
                  ),
                ),

                const SizedBox(height: 2),

                DecoratedBox(
                  decoration: BoxDecoration(
                    color: period == null
                        ? scheme.surfaceContainer
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Text(
                    period ?? "12월 21일 ~ 12월 27일",
                    style: text.bodySmall!.copyWith(
                      color: period == null
                          ? Colors.transparent
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
