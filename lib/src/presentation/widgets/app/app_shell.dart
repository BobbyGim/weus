import "package:go_router/go_router.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:lucide_icons_flutter/lucide_icons.dart";
import "package:material_ui/material_ui.dart";

import "tab_scroll_reset.dart";

/// 셸 라우트의 탭들을 감싸는 하단 탭. 로고 헤더는 각 탭 화면 맨 위의 AppHeader.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  static const _tabs = [
    (label: "홈", icon: LucideIcons.house, path: "/"),
    (label: "일정", icon: LucideIcons.calendarDays, path: "/schedule"),
    (label: "그룹", icon: LucideIcons.users, path: "/group"),
    (label: "QT·PBS", icon: LucideIcons.bookOpenText, path: "/devotion"),
    (label: "마이페이지", icon: LucideIcons.user, path: "/mypage"),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      // 헤더는 고정하지 않고 각 탭 화면 맨 위에 둔다 (AppHeader). 상태 표시줄 아래부터 그린다.
      body: SafeArea(bottom: false, child: shell),
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        // Re-tapping the current tab pops it back to its root. 어느 탭이든 누르면
        // 그 탭 목록을 맨 위로 (TabScrollReset).
        onDestinationSelected: (i) {
          shell.goBranch(i, initialLocation: i == shell.currentIndex);

          ref.read(tabSelectionProvider.notifier).select(_tabs[i].path);
        },
        destinations: [
          for (final t in _tabs)
            // Lucide has no filled variant: the selected tab differs by
            // color only (navigationBarTheme).
            NavigationDestination(icon: Icon(t.icon), label: t.label),
        ],
      ),
    );
  }
}
