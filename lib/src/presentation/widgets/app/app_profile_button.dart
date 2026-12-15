import "package:go_router/go_router.dart";
import "package:lucide_icons_flutter/lucide_icons.dart";
import "package:material_ui/material_ui.dart";

/// 탭 헤더 오른쪽 프로필 버튼. 마이페이지를 연다 (iOS 앱의 계정 버튼 자리).
class AppProfileButton extends StatelessWidget {
  const AppProfileButton({super.key});

  @override
  Widget build(BuildContext context) {
    // 배경 없이 아이콘만. 왼쪽 로고(높이 28)와 같은 크기, 검정(primary).
    return IconButton(
      tooltip: "마이페이지",
      onPressed: () => context.push("/mypage"),
      icon: Icon(
        LucideIcons.userRound,
        size: 28,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}
