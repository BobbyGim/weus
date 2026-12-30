import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";
import "package:weus/src/utils/utils.dart";

/// QT·PBS 목록 한 장: 본문(성경 구절)과 날짜, 아래에 묵상 두 줄 미리보기.
/// [draft]면 저장 버튼을 누르지 않은 글이라 본문 옆에 "작성 중"을 붙인다. 카드 전체를 누르면 [onTap].
class DevotionCard extends StatelessWidget {
  const DevotionCard({
    super.key,
    required this.passage,
    required this.date,
    required this.preview,
    required this.onTap,
    this.draft = false,
  });

  final String passage;

  final DateTime date;

  final String preview;

  final bool draft;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final text = Theme.of(context).textTheme;

    return Card(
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
                  Expanded(
                    child: Text(
                      passage,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleMedium,
                    ),
                  ),

                  if (draft) ...[
                    const SizedBox(width: AppSpacing.sm),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      child: Text(
                        "작성 중",
                        style: text.labelSmall!.copyWith(
                          color: scheme.onSecondaryContainer,
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(width: AppSpacing.sm),

                  Text(
                    formatMonthDayWeekday(date),
                    style: text.labelMedium!.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.sm),

              Text(
                preview,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: text.bodyMedium!.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
