import "package:flutter_hooks/flutter_hooks.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

import "hooks/hooks.dart";

/// 홈 바로가기로 여는 PBS 작성: 본문·관찰·해석·적용.
class PbsWritePage extends HookWidget {
  const PbsWritePage({super.key});

  @override
  Widget build(BuildContext context) {
    final form = usePbsWritePage();

    final text = Theme.of(context).textTheme;

    // 입력칸 아래 남는 높이를 비워 두고 버튼은 맨 아래(키보드가 올라오면 키보드 바로 위).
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
          child: CustomScrollView(
            physics: const ClampingScrollPhysics(),
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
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
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),

                      const SizedBox(height: AppSpacing.lg),

                      for (final (i, f) in form.fields.indexed) ...[
                        if (i > 0) const SizedBox(height: AppSpacing.lg),

                        Text(f.label, style: text.titleSmall),

                        const SizedBox(height: AppSpacing.sm),

                        TextField(
                          controller: f.input,
                          autofocus: i == 0,
                          minLines: i == 0 ? 1 : 4,
                          maxLines: i == 0 ? 1 : null,
                          textInputAction: i == 0
                              ? TextInputAction.next
                              : TextInputAction.newline,
                          decoration: InputDecoration(hintText: f.hint),
                        ),
                      ],

                      const Spacer(),

                      const SizedBox(height: AppSpacing.lg),

                      FilledButton(
                        onPressed: form.save,
                        child: const Text("저장"),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
