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

    // 카드 대신 화면 바탕 위에 줄을 놓고, 섹션 사이는 굵은 회색 띠로 나눈다
    // (토스·당근 같은 설정 목록 방식).
    // 탭 헤더의 프로필 버튼에서 push로 여는 전체 화면.
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallback: "/"),
        title: const Text("마이페이지"),
      ),
      body: ListView(
        // 화면에 다 들어가면 스크롤·바운스 없이 고정. 글자를 키우거나 작은 화면에서 넘칠 때만 스크롤.
        physics: const ClampingScrollPhysics(),
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        children: [
          // 불러오는 동안은 이름·이메일 자리가 비어 있다.
          AppEntrance(
            child: MyProfileHeader(
              name: page.name,
              email: page.email,
              onTap: page.openInfo,
            ),
          ),

          // 섹션(띠 + 제목 + 메뉴)마다 하나씩 차례로 나타난다.
          for (final (si, s) in _sections.indexed)
            AppEntrance(
              index: si + 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ColoredBox(
                    color: scheme.surfaceContainerLow,
                    child: const SizedBox(height: AppSpacing.sm),
                  ),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.xl,
                      AppSpacing.xl,
                      AppSpacing.xl,
                      AppSpacing.xs,
                    ),
                    child: Text(
                      s.title,
                      style: text.labelMedium!.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),

                  for (final m in s.menus)
                    MyMenuTile(
                      icon: m.icon,
                      label: m.label,
                      onTap: () => page.openMenu(m.path),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
