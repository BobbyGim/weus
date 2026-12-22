import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:go_router/go_router.dart";
import "package:lucide_icons_flutter/lucide_icons_600.dart";

/// 홈 바로가기 메뉴 목록 (최대 4개, 순서대로 왼쪽부터).
/// 전체 화면은 자기 탭으로 바꾸지 않고 홈 위에 쌓아서(push) 닫으면 홈으로 돌아온다.
/// 주소는 원래 탭 아래 그대로라 딥링크로 열면 그 탭 위에 열린다.
/// [writes]는 바로가기 메뉴 위의 QT·PBS 쓰기 두 칸 (왼쪽 QT, 오른쪽 PBS). 작성 화면도 홈 위에 쌓는다.
({
  List<({IconData icon, String label, VoidCallback onTap})> menus,
  List<({IconData icon, String label, String caption, VoidCallback onTap})>
  writes,
})
useHomePage() {
  final context = useContext();

  return (
    menus: [
      (
        icon: LucideIcons600.search,
        label: "그룹 찾기",
        onTap: () => context.push("/group/explore"),
      ),

      (
        icon: LucideIcons600.plus,
        label: "그룹 만들기",
        onTap: () => context.push("/group/new"),
      ),

      (
        icon: LucideIcons600.bookOpenText,
        label: "QT·PBS",
        onTap: () => context.go("/devotion"),
      ),

      (
        icon: LucideIcons600.handHeart,
        label: "기도",
        onTap: () => context.push("/prayer"),
      ),
    ],
    writes: [
      (
        icon: LucideIcons600.notebookPen,
        label: "QT 쓰기",
        caption: "묵상하고 적용하기",
        onTap: () => context.push("/qt/new"),
      ),

      (
        icon: LucideIcons600.notebookPen,
        label: "PBS 쓰기",
        caption: "관찰 · 해석 · 적용",
        onTap: () => context.push("/pbs/new"),
      ),
    ],
  );
}
