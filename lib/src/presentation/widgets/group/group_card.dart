import "package:lucide_icons_flutter/lucide_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";

/// 모임 목록 한 칸 (내 모임, 모임 찾기). 회색 카드 안에 제목, 소개(최대 2줄), 멤버 수만 둔다
/// (카테고리는 상세에서만). [badge]가 있으면 멤버 수 옆에 붙이고 (예: 참여 중),
/// [count]가 있으면 제목 오른쪽에 대기 중인 가입 신청 수를 붙인다.
class GroupCard extends StatelessWidget {
  const GroupCard({
    super.key,
    required this.name,
    required this.description,
    required this.memberCount,
    required this.onTap,
    this.badge,
    this.badgeHighlighted = false,
    this.count,
  });

  final String name;

  final String description;

  final int memberCount;

  final VoidCallback onTap;

  final String? badge;

  /// true면 [badge]를 primary 색으로 (참여 중), false면 회색 (신청 중).
  final bool badgeHighlighted;

  /// 대기 중인 가입 신청 수. null이나 0이면 숨긴다.
  final int? count;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final text = Theme.of(context).textTheme;

    final meta = text.labelMedium!.copyWith(color: scheme.onSurfaceVariant);

    final requests = count ?? 0;

    // 카드 전체가 눌린다. 눌림 반응이 둥근 모서리 안에 머물게 Material로 감싼다.
    return Material(
      color: scheme.surfaceContainer,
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
                  Expanded(
                    child: Text(
                      name,
                      style: text.titleMedium!.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                  if (requests > 0) ...[
                    const SizedBox(width: AppSpacing.sm),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.error,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      child: Text(
                        "신청 $requests",
                        style: text.labelSmall!.copyWith(
                          color: scheme.onError,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ],
              ),

              if (description.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xs),

                Text(
                  description,
                  style: text.bodyMedium!.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],

              const SizedBox(height: AppSpacing.md),

              Row(
                children: [
                  Icon(
                    LucideIcons.users,
                    size: 14,
                    color: scheme.onSurfaceVariant,
                  ),

                  const SizedBox(width: AppSpacing.xs),

                  Text("멤버 $memberCount명", style: meta),

                  if (badge != null) ...[
                    Text("  ·  ", style: meta),

                    Text(
                      badge!,
                      style: meta.copyWith(
                        color: badgeHighlighted
                            ? scheme.primary
                            : scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
