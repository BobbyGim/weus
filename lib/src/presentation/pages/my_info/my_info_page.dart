import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:lucide_icons_flutter/lucide_icons.dart";
import "package:material_ui/material_ui.dart";

import "package:weus/src/presentation/theme/theme.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

import "hooks/hooks.dart";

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
        label: "로그아웃 중",
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            // 소제목과 닉네임은 같은 크기·같은 여백, 색으로만 구분한다.
            Padding(
              padding: const EdgeInsets.only(left: AppSpacing.xs),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "닉네임",
                    style: text.bodyLarge!.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),

                  Row(
                    children: [
                      // 불러오는 동안은 비워 둔다.
                      Expanded(
                        child: Text(
                          page.nickname,
                          style: text.bodyLarge!.copyWith(
                            color: const Color(0xFF000000),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      // 기본 48보다 작게(44, 최소 터치 크기) 해 소제목과의 간격이 벌어지지 않게.
                      IconButton(
                        onPressed: page.editNickname,
                        tooltip: "닉네임 수정",
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 44,
                          minHeight: 44,
                        ),
                        icon: Icon(
                          LucideIcons.pencil,
                          size: 18,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.xxl),

            OutlinedButton(onPressed: page.signOut, child: const Text("로그아웃")),
          ],
        ),
      ),
    );
  }
}
