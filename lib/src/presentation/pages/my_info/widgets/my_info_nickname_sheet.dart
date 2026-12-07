import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";

import "hooks/hooks.dart";

/// 닉네임 변경 바텀시트. 내용 높이만큼 올라오고, 키보드가 올라오면 저장 버튼이
/// 키보드 바로 위에 온다. 저장 중에는 저장 버튼만 로딩 표시로 바뀐다.
/// 겹치는 닉네임이면 입력칸 아래에 서버 문구를 보여 준다.
class MyInfoNicknameSheet extends HookConsumerWidget {
  const MyInfoNicknameSheet({super.key, required this.current});

  final String current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = useMyInfoNicknameSheet(ref, current);

    final scheme = Theme.of(context).colorScheme;

    final text = Theme.of(context).textTheme;

    return Padding(
      // 저장 버튼이 키보드에 가리지 않게.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.xl,
            AppSpacing.xl,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text("닉네임 변경", style: text.titleMedium),

              const SizedBox(height: AppSpacing.lg),

              TextField(
                controller: form.input,
                autofocus: true,
                // 저장하는 동안은 입력을 막는다 (키보드는 그대로).
                readOnly: form.saving,
                maxLength: 20,
                autocorrect: false,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => form.save?.call(),
                decoration: InputDecoration(
                  hintText: "2~20자",
                  errorText: form.error,
                  helperText: form.error == null ? "다른 사람과 겹치지 않아야 해요" : null,
                  helperStyle: text.bodySmall!.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.xl),

              // 저장하는 동안은 버튼이 꺼지고 글자 대신 로딩 표시가 돈다.
              FilledButton(
                onPressed: form.save,
                child: form.saving
                    ? SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: scheme.onSurfaceVariant,
                          semanticsLabel: "저장 중",
                        ),
                      )
                    : const Text("저장"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
