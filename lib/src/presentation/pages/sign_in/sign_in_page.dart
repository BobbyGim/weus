import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

import "hooks/hooks.dart";
import "widgets/widgets.dart";

/// 이메일·비밀번호 로그인. 로그인 안 했으면 라우터가 여기로 보낸다.
class SignInPage extends HookConsumerWidget {
  const SignInPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = useSignInPage(ref);

    final scheme = Theme.of(context).colorScheme;

    final text = Theme.of(context).textTheme;

    // 네이버 로그인처럼 키보드가 올라와도 화면은 그대로(키보드가 아래를 덮음).
    // 그래서 로고·입력칸·로그인 버튼을 위에서부터 쌓아 화면 위쪽 절반 안에 두고, 소셜
    // 로그인·회원가입은 맨 아래(키보드가 덮어도 되는 자리)에 둔다. 스크롤 없이 모든 화면에
    // 맞도록 로고 칸이 남는 높이를 다 차지하고, 로고는 그 가운데에 원래 크기로(모자라면 줄어든다).
    return AppLoadingOverlay(
      loading: form.loading,
      label: "로그인 중",
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: SafeArea(
          child: AutofillGroup(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              // 위 묶음(로고·입력칸·로그인)은 위에서부터, 아래 묶음(소셜·회원가입)은 맨 아래.
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: AppSpacing.xxl),

                        // 아래 묶음을 뺀 남는 높이 가운데에 두고, 모자라면 비율대로 줄어든다.
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            // 스플래시처럼 로고 마크 아래에 워드마크 "WeUs".
                            // dev·staging은 7번 누르면 테스트 계정이 채워진다.
                            child: GestureDetector(
                              onTap: form.onLogoTap,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Image.asset(
                                    "assets/image/logo_mark.png",
                                    height: 88,
                                    excludeFromSemantics: true,
                                  ),

                                  const SizedBox(height: AppSpacing.lg),

                                  Text(
                                    "WeUs",
                                    style: text.displaySmall!.copyWith(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: AppSpacing.xxxl),

                        TextField(
                          controller: form.email,
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: const [AutofillHints.email],
                          autocorrect: false,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            hintText: "이메일",
                            // 비어 있으면 빈 버튼 칸이 남지 않게 아예 뺀다.
                            suffixIcon: form.email.text.isEmpty
                                ? null
                                : AppFieldSuffix(controller: form.email),
                          ),
                        ),

                        const SizedBox(height: AppSpacing.md),

                        TextField(
                          controller: form.password,
                          obscureText: form.obscure,
                          autofillHints: const [AutofillHints.password],
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) {
                            if (form.canSubmit) form.submit();
                          },
                          decoration: InputDecoration(
                            hintText: "비밀번호",
                            suffixIcon: AppFieldSuffix(
                              controller: form.password,
                              obscure: form.obscure,
                              onToggleObscure: form.toggleObscure,
                            ),
                          ),
                        ),

                        const SizedBox(height: AppSpacing.xxl),

                        FilledButton(
                          onPressed: form.canSubmit ? form.submit : null,
                          child: const Text("로그인"),
                        ),
                      ],
                    ),
                  ),

                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: AppSpacing.xxl),

                      Row(
                        children: [
                          const Expanded(child: Divider()),

                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                            ),
                            child: Text(
                              "또는",
                              style: text.bodySmall!.copyWith(
                                color: AppColors.gray400,
                              ),
                            ),
                          ),

                          const Expanded(child: Divider()),
                        ],
                      ),

                      const SizedBox(height: AppSpacing.xxl),

                      SocialSignInButton.kakao(onPressed: form.notReady),

                      // 국내 앱들처럼 Apple 로그인은 iOS에서만.
                      if (Theme.of(context).platform == TargetPlatform.iOS) ...[
                        const SizedBox(height: AppSpacing.sm),

                        SocialSignInButton.apple(onPressed: form.notReady),
                      ],

                      const SizedBox(height: AppSpacing.lg),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "아직 회원이 아니신가요?",
                            style: text.bodyMedium!.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),

                          TextButton(
                            onPressed: form.openSignUp,
                            child: const Text("회원가입"),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
