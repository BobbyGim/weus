import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:lucide_icons_flutter/lucide_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/domain/domain.dart";
import "package:weus/src/presentation/theme/theme.dart";
import "package:weus/src/presentation/widgets/widgets.dart";
import "package:weus/src/utils/utils.dart";

import "hooks/hooks.dart";

/// QT·PBS 글 한 편: 본문과 날짜, 그 아래 칸들을 쓰는 순서대로. 내 글이면 오른쪽 위에 수정 버튼.
class DevotionDetailPage extends HookConsumerWidget {
  const DevotionDetailPage({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (:data, :retry, :edit) = useDevotionDetailPage(ref, id);

    final scheme = Theme.of(context).colorScheme;

    final text = Theme.of(context).textTheme;

    final post = data.value?.devotion;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: const AppBackButton(fallback: "/devotion"),
        // QT는 본문 장절("창세기 1:1"), PBS는 종류 이름. 받기 전에는 비워 둔다.
        title: Text(switch (post?.type) {
          DevotionType.qt => post!.passage,
          DevotionType.pbs => "PBS",
          null => "",
        }),
        actions: [
          if (edit != null)
            IconButton(
              onPressed: edit,
              tooltip: "수정",
              icon: const Icon(LucideIcons.pencil),
            ),
        ],
      ),
      body: post == null
          ? Center(
              child: data.hasError
                  ? AppRetry(message: "글을 불러오지 못했어요", onRetry: retry)
                  : const CircularProgressIndicator(),
            )
          : ListView(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.sm,
                AppSpacing.xl,
                AppSpacing.xxl + MediaQuery.paddingOf(context).bottom,
              ),
              children: [
                // QT는 헤더에 본문이 있어 날짜만 둔다.
                if (post.type == DevotionType.pbs) ...[
                  Text(post.passage, style: text.titleLarge),

                  const SizedBox(height: AppSpacing.xs),
                ],

                // 쓴 날짜는 오른쪽에.
                Text(
                  formatMonthDayWeekday(post.createdAt.toLocal()),
                  textAlign: TextAlign.end,
                  style: text.labelMedium!.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),

                for (final s in post.type.sections) ...[
                  const SizedBox(height: AppSpacing.xxl),

                  Text(s.label, style: text.titleSmall),

                  const SizedBox(height: AppSpacing.sm),

                  // 비운 칸도 순서가 보이게 자리를 두고 안내만 흐리게.
                  Text(
                    post.sections[s.key] ?? "쓰지 않았어요",
                    style: post.sections[s.key] == null
                        ? text.bodyMedium!.copyWith(
                            color: scheme.onSurfaceVariant,
                          )
                        : text.bodyLarge,
                  ),
                ],
              ],
            ),
    );
  }
}
