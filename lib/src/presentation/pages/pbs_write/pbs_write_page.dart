import "package:flutter_hooks/flutter_hooks.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

import "hooks/hooks.dart";

/// 홈 바로가기로 여는 PBS 작성: 본문 → 관찰 → 해석 → 적용을 한 칸씩 차례로.
class PbsWritePage extends HookWidget {
  const PbsWritePage({super.key});

  @override
  Widget build(BuildContext context) {
    final form = usePbsWritePage();

    final text = Theme.of(context).textTheme;

    final colors = Theme.of(context).colorScheme;

    // 버튼은 맨 아래에 고정(키보드가 올라오면 키보드 바로 위), 입력칸이 남는 높이를 채운다.
    return AppLeaveGuard(
      dirty: form.dirty,
      child: Scaffold(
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
                // 다 쓰고 나서야 저장이 안 된다는 걸 알지 않게, 쓰기 전에 알린다.
                // shortcut: 저장소가 생기면 이 안내를 지운다
                Text(
                  "저장 기능은 준비 중이라 쓴 내용이 남지 않아요.",
                  style: text.bodyMedium!.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: AppSpacing.lg),

                // 지금 몇 번째 칸인지: 숫자와 막대.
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

                // 칸마다 key가 달라 새로 만들어지고, autofocus로 키보드가 그 칸에 붙는다.
                // 본문(성경 구절)은 한 줄이라 늘리지 않고, 나머지 칸은 남는 높이를 채운다.
                if (form.step == 0) ...[
                  TextField(
                    key: const ValueKey(0),
                    controller: form.field.input,
                    autofocus: true,
                    textInputAction: TextInputAction.next,
                    onSubmitted: (_) => form.next?.call(),
                    decoration: InputDecoration(hintText: form.field.hint),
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
