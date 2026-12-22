import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:lucide_icons_flutter/lucide_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

import "hooks/hooks.dart";

/// 홈 바로가기로 여는 PBS 작성: 본문 → 관찰 → 해석 → 적용을 한 칸씩 차례로.
class PbsWritePage extends HookConsumerWidget {
  const PbsWritePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = usePbsWritePage(ref);

    final text = Theme.of(context).textTheme;

    final colors = Theme.of(context).colorScheme;

    // 버튼은 맨 아래에 고정(키보드가 올라오면 키보드 바로 위), 입력칸이 남는 높이를 채운다.
    return AppLoadingOverlay(
      loading: form.sending,
      label: "저장하는 중",
      child: Scaffold(
        // 맨 아래 이전·다음 버튼(높이 50 + 아래 여백 16) 위에 뜨게 올린다.
        floatingActionButton: Padding(
          padding: const EdgeInsets.only(bottom: 64),
          child: AppDraftFab(
            saving: form.draftSaving,
            onPressed: form.saveDraft,
          ),
        ),
        appBar: AppBar(
          centerTitle: true,
          leading: const AppBackButton(fallback: "/"),
          title: const Text("PBS 작성"),
        ),
        body: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.sm,
              AppSpacing.xl,
              AppSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 지금 몇 번째 칸인지(숫자와 막대).
                Text(
                  "${form.step + 1} / ${form.total}",
                  style: text.labelMedium!.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: AppSpacing.sm),

                LinearProgressIndicator(
                  value: (form.step + 1) / form.total,
                  borderRadius: BorderRadius.circular(2),
                ),

                const SizedBox(height: AppSpacing.xxl),

                Text(form.field.label, style: text.titleLarge),

                const SizedBox(height: AppSpacing.sm),

                // 칸마다 key가 달라 새로 만들어지고, 본문 다음 칸부터는 autofocus로 키보드가 그 칸에 붙는다.
                // 본문(성경 구절)은 한 줄이라 늘리지 않고, 나머지 칸은 남는 높이를 채운다.
                if (form.step == 0) ...[
                  // 본문은 셀렉트 박스처럼 눌러서 시트에서 고른다.
                  TextField(
                    key: const ValueKey(0),
                    controller: form.field.input,
                    readOnly: true,
                    onTap: form.field.pick,
                    decoration: InputDecoration(
                      hintText: form.field.hint,
                      suffixIcon: const Icon(LucideIcons.chevronDown),
                    ),
                  ),

                  const Spacer(),
                ] else
                  Expanded(
                    child: TextField(
                      key: ValueKey(form.step),
                      controller: form.field.input,
                      autofocus: true,
                      expands: true,
                      maxLines: null,
                      textAlignVertical: TextAlignVertical.top,
                      textInputAction: TextInputAction.newline,
                      decoration: InputDecoration(hintText: form.field.hint),
                    ),
                  ),

                const SizedBox(height: AppSpacing.lg),

                Row(
                  children: [
                    if (form.prev != null) ...[
                      Expanded(
                        child: OutlinedButton(
                          onPressed: form.prev,
                          child: const Text("이전"),
                        ),
                      ),

                      const SizedBox(width: AppSpacing.sm),
                    ],

                    Expanded(
                      flex: 2,
                      child: FilledButton(
                        onPressed: form.next,
                        child: Text(form.last ? "저장" : "다음"),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
