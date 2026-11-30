import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:lucide_icons_flutter/lucide_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

import "hooks/hooks.dart";

/// 일정 상세: 종류(내 일정·공동일정), 제목, 날짜, 설명 전체.
/// 내 일정이면 위에 수정·삭제 버튼이 있다.
class ScheduleDetailPage extends HookConsumerWidget {
  const ScheduleDetailPage({
    super.key,
    required this.scheduleId,
    required this.shared,
  });

  final int scheduleId;

  /// 공동일정이면 true (내 일정과 id가 겹칠 수 있다).
  final bool shared;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = useScheduleDetailPage(ref, id: scheduleId, shared: shared);

    final schedule = page.schedule;

    final scheme = Theme.of(context).colorScheme;

    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: const AppBackButton(fallback: "/schedule"),
        title: const Text("일정"),
        actions: [
          if (page.edit != null)
            IconButton(
              onPressed: page.edit,
              tooltip: "수정",
              icon: const Icon(LucideIcons.pencil),
            ),

          if (page.delete != null)
            IconButton(
              onPressed: page.delete,
              tooltip: "삭제",
              icon: const Icon(LucideIcons.trash2),
            ),
        ],
      ),
      body: schedule == null
          ? Center(
              child: page.loading
                  ? const CircularProgressIndicator()
                  : Text("찾을 수 없는 일정이에요", style: text.titleMedium),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.lg,
                AppSpacing.xl,
                AppSpacing.xxxl,
              ),
              children: [
                // 일정 카드의 점과 같은 색: 공동일정은 민트, 내 일정은 파랑.
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: schedule.isShared
                            ? scheme.tertiary
                            : scheme.primary,
                        shape: BoxShape.circle,
                      ),
                    ),

                    const SizedBox(width: AppSpacing.sm),

                    Text(
                      schedule.isShared ? "공동일정" : "내 일정",
                      style: text.labelLarge!.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: AppSpacing.sm),

                Text(schedule.title, style: text.headlineSmall),

                const SizedBox(height: AppSpacing.md),

                Row(
                  children: [
                    Icon(
                      LucideIcons.calendarDays,
                      size: 18,
                      color: scheme.onSurfaceVariant,
                    ),

                    const SizedBox(width: AppSpacing.sm),

                    Expanded(
                      child: Text(
                        page.date,
                        style: text.bodyMedium!.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: AppSpacing.xxl),

                Text(
                  schedule.description.isEmpty
                      ? "설명이 없어요"
                      : schedule.description,
                  style: text.bodyLarge!.copyWith(
                    color: schedule.description.isEmpty
                        ? scheme.onSurfaceVariant
                        : null,
                  ),
                ),
              ],
            ),
    );
  }
}
