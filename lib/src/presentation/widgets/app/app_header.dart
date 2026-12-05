import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";

/// 탭 화면 맨 위 로고 헤더. 고정이 아니라 각 탭의 목록 첫 칸에 넣어 스크롤하면 같이 올라간다.
/// 목록이 이미 좌우 여백(16)을 주면 [inset]을 false로 둔다.
class AppHeader extends StatelessWidget {
  const AppHeader({super.key, this.inset = true});

  final bool inset;

  @override
  Widget build(BuildContext context) {
    // 예전 AppBar와 같은 높이·위치: 56 높이, 왼쪽 16.
    return Container(
      height: kToolbarHeight,
      alignment: Alignment.centerLeft,
      padding: EdgeInsets.only(left: inset ? AppSpacing.lg : 0),
      child: Image.asset("assets/image/header_logo.png", height: 28),
    );
  }
}
