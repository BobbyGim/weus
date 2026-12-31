import "package:flutter/services.dart";
import "package:go_router/go_router.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:lucide_icons_flutter/lucide_icons.dart";
import "package:material_ui/material_ui.dart";

import "app_tab_bar.dart";
import "tab_scroll_reset.dart";

/// 셸 라우트의 탭들을 감싸는 하단 탭. 로고 헤더는 각 탭 화면 맨 위의 AppHeader.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  static const _tabs = [
    (label: "홈", icon: LucideIcons.house, path: "/"),
    // 혼자 매일 쓰는 것(성경, QT·PBS) 다음에 함께 쓰는 것(그룹, 일정).
    // 순서는 app_router.dart의 셸 가지 순서와 같아야 한다.
    (label: "성경", icon: LucideIcons.bookMarked, path: "/bible"),
    (label: "QT·PBS", icon: LucideIcons.bookOpenText, path: "/devotion"),
    (label: "그룹", icon: LucideIcons.users, path: "/group"),
    (label: "일정", icon: LucideIcons.calendarDays, path: "/schedule"),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      // 떠 있는 탭 캡슐 뒤로 화면 내용이 비치게 (캡슐 둘레가 흰 띠로 덮이지 않게).
      // 탭 바 높이는 아래 여백(MediaQuery padding)으로 넘어가 목록 끝이 캡슐에 가리지 않는다.
      extendBody: true,
      // 헤더는 고정하지 않고 각 탭 화면 맨 위에 둔다 (AppHeader). 상태 표시줄 아래부터 그린다.
      body: SafeArea(bottom: false, child: shell),
      bottomNavigationBar: AppTabBar(
        tabs: [for (final t in _tabs) (label: t.label, icon: t.icon)],
        currentIndex: shell.currentIndex,
        // Re-tapping the current tab pops it back to its root. 어느 탭이든 누르면
        // 그 탭 목록을 맨 위로 (TabScrollReset).
        onSelect: (i) {
          HapticFeedback.lightImpact();

          shell.goBranch(i, initialLocation: i == shell.currentIndex);

          ref.read(tabSelectionProvider.notifier).select(_tabs[i].path);
        },
      ),
    );
  }
}
