import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:lucide_icons_flutter/lucide_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

import "hooks/hooks.dart";
import "widgets/widgets.dart";

// shortcut: menus with a null path are placeholders with no-op taps, give
// each its route when the page behind it exists.
const _sections = [
  (
    title: "설정",
    menus: [
      (label: "알림 설정", icon: LucideIcons.bell, path: "/mypage/notifications"),
    ],
  ),
  (
    title: "고객지원",
    menus: [
      (label: "공지사항", icon: LucideIcons.megaphone, path: null),
      (label: "문의하기", icon: LucideIcons.messageCircle, path: null),
      (label: "이용약관", icon: LucideIcons.fileText, path: null),
    ],
  ),
];

class MyPage extends HookConsumerWidget {
  const MyPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = useMyPage(ref);

    final scheme = Theme.of(context).colorScheme;

    final text = Theme.of(context).textTheme;

    return ListView(
      // 화면에 다 들어가면 스크롤·바운스 없이 고정. 글자를 키우거나 작은 화면에서 넘칠 때만 스크롤.
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      children: [
        const AppHeader(inset: false),

        const SizedBox(height: AppSpacing.lg),

        // 불러오는 동안은 빈 카드.
        AppEntrance(
          path: "/mypage",
          child: MyProfileCard(
            name: page.name,
            email: page.email,
            onTap: page.openInfo,
          ),
        ),

        // 섹션(제목 + 메뉴 카드)마다 하나씩 차례로 올라온다.
        for (final (si, s) in _sections.indexed)
          AppEntrance(
            path: "/mypage",
            index: si + 1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xs,
                    AppSpacing.xxl,
                    AppSpacing.xs,
                    AppSpacing.sm,
                  ),
                  child: Text(
                    s.title,
                    style: text.titleSmall!.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),

                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      for (final (i, m) in s.menus.indexed) ...[
                        if (i > 0) const Divider(),

                        MyMenuTile(
                          icon: m.icon,
                          label: m.label,
                          onTap: () => page.openMenu(m.path),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
