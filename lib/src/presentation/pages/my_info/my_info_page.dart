import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:lucide_icons_flutter/lucide_icons.dart";
import "package:material_ui/material_ui.dart";

import "package:weus/src/presentation/theme/theme.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

import "hooks/hooks.dart";
import "widgets/widgets.dart";

class MyInfoPage extends HookConsumerWidget {
  const MyInfoPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = useMyInfoPage(ref);

    final scheme = Theme.of(context).colorScheme;

    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: const AppBackButton(fallback: "/mypage"),
        title: const Text("내 정보"),
      ),
      body: AppLoadingOverlay(
        loading: page.busy,
        label: page.busyLabel,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            // 이름·이메일은 바꿀 수 없어 수정 버튼이 없다.
            MyInfoField(label: "이름", value: page.name),

            const SizedBox(height: AppSpacing.lg),

            MyInfoField(
              label: "닉네임",
              value: page.nickname,
              // 기본 48보다 작게(44, 최소 터치 크기) 해 소제목과의 간격이 벌어지지 않게.
              action: IconButton(
                onPressed: page.editNickname,
                tooltip: "닉네임 수정",
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                icon: Icon(
                  LucideIcons.pencil,
                  size: 18,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            MyInfoField(label: "이메일", value: page.email),

            const SizedBox(height: AppSpacing.xxl),

            OutlinedButton(onPressed: page.signOut, child: const Text("로그아웃")),

            const SizedBox(height: AppSpacing.xl),

            // 되돌릴 수 없는 행동이라 로그아웃과 떨어뜨리고 덜 눈에 띄게 둔다.
            // 글자는 작게, 누르는 영역은 44 높이를 지킨다. 왼쪽은 닉네임과 줄을 맞춘다.
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: page.withdraw,
                style: TextButton.styleFrom(
                  foregroundColor: scheme.onSurfaceVariant,
                  textStyle: text.bodySmall,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                  ),
                  minimumSize: const Size(44, 44),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  overlayColor: Colors.transparent,
                  splashFactory: NoSplash.splashFactory,
                ),
                child: const Text("회원 탈퇴"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
