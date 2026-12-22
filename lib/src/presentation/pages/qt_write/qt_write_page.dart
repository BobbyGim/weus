import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:lucide_icons_flutter/lucide_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

import "hooks/hooks.dart";

/// 홈 바로가기로 여는 QT 작성: 본문·묵상·적용.
class QtWritePage extends HookConsumerWidget {
  const QtWritePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = useQtWritePage(ref);

    final text = Theme.of(context).textTheme;

    // 입력칸 아래 남는 높이를 비워 두고 버튼은 맨 아래(키보드가 올라오면 키보드 바로 위).
    return AppLoadingOverlay(
      loading: form.sending,
      label: "저장하는 중",
      child: Scaffold(
        // 맨 아래 저장 버튼(높이 50 + 아래 여백 16) 위에 뜨게 올린다. 키보드가 올라오면
        // 저장 버튼은 스크롤되어 키보드 아래로 가니, 그때는 키보드 바로 위에 둔다.
        floatingActionButton: Padding(
          padding: EdgeInsets.only(bottom: form.keyboardOpen ? 0 : 64),
          child: AppDraftFab(
            saving: form.draftSaving,
            onPressed: form.saveDraft,
          ),
        ),
        appBar: AppBar(
          centerTitle: true,
          leading: const AppBackButton(fallback: "/"),
          title: const Text("QT 작성"),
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
                      for (final (i, f) in form.fields.indexed) ...[
                        if (i > 0) const SizedBox(height: AppSpacing.lg),

                        Text(f.label, style: text.titleSmall),

                        const SizedBox(height: AppSpacing.sm),

                        // 본문은 셀렉트 박스처럼 눌러서 시트에서 고른다.
                        TextField(
                          controller: f.input,
                          readOnly: f.pick != null,
                          onTap: f.pick,
                          minLines: i == 0 ? 1 : 4,
                          maxLines: i == 0 ? 1 : null,
                          textInputAction: TextInputAction.newline,
                          decoration: InputDecoration(
                            hintText: f.hint,
                            suffixIcon: f.pick == null
                                ? null
                                : const Icon(LucideIcons.chevronDown),
                          ),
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
