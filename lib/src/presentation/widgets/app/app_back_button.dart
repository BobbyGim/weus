import "package:go_router/go_router.dart";
import "package:lucide_icons_flutter/lucide_icons.dart";
import "package:material_ui/material_ui.dart";

/// Header back button of a full-screen page pushed over the tabs.
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, required this.fallback});

  /// Where to go when the page was opened by deep link, with nothing to pop.
  final String fallback;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: "뒤로",
      icon: const Icon(LucideIcons.chevronLeft),
      // maybePop이라 화면의 PopScope(예: AppLeaveGuard)가 나가기를 막을 수 있다.
      onPressed: () => context.canPop()
          ? Navigator.of(context).maybePop()
          : context.go(fallback),
    );
  }
}
