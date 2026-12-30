import "package:material_ui/material_ui.dart";

/// 나가기를 막아 iOS 스와이프 뒤로가 꺼진 화면에서 그 자리를 대신하는 투명한 띠. Stack에서 내용 위에 놓는다.
/// 왼쪽 가장자리에서 밀고 놓으면 뒤로가기 버튼처럼 나가기를 시도한다. 탭은 아래 위젯으로 그대로 간다.
class AppLeaveSwipe extends StatelessWidget {
  const AppLeaveSwipe({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 0,
      top: 0,
      bottom: 0,
      // iOS 뒤로가기 끌기가 시작되는 폭과 같다.
      width: 20,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        // 가장자리에서 충분히 밀었거나 빠르게 튕겼을 때만.
        onHorizontalDragEnd: (d) {
          if (d.localPosition.dx > 60 || (d.primaryVelocity ?? 0) > 700) {
            Navigator.of(context).maybePop();
          }
        },
      ),
    );
  }
}
