import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";

import "app_profile_button.dart";

/// 탭 화면 맨 위 로고 헤더. 고정이 아니라 각 탭의 목록 첫 칸에 넣어 스크롤하면 같이 올라간다.
/// 오른쪽은 마이페이지로 가는 프로필 버튼. 목록이 이미 좌우 여백(16)을 주면 [inset]을 false로 둔다.
class AppHeader extends StatelessWidget {
  const AppHeader({super.key, this.inset = true});

  final bool inset;

  @override
  Widget build(BuildContext context) {
    // 예전 AppBar와 같은 높이·위치: 56 높이, 왼쪽 16. 버튼은 헤더 actions처럼 가장자리 16.
    return Container(
      height: kToolbarHeight,
      padding: EdgeInsets.symmetric(horizontal: inset ? AppSpacing.lg : 0),
      child: Row(
        children: [
          Image.asset("assets/image/header_logo.png", height: 28),

          const Spacer(),

          const AppProfileButton(),
        ],
      ),
    );
  }
}
