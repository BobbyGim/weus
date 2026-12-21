import "package:flutter_hooks/flutter_hooks.dart";
import "package:lucide_icons_flutter/lucide_icons_600.dart";
import "package:material_ui/material_ui.dart";

import "hooks/hooks.dart";

/// 작성 화면의 자동 저장 버튼. 저장하는 동안([saving]) 아이콘이 돌고,
/// 누르면 [onPressed]로 바로 저장한다. 앱의 다른 플로팅 버튼([AppFab])처럼 검은 배경에 흰 아이콘이다.
class AppDraftFab extends HookWidget {
  const AppDraftFab({super.key, required this.saving, required this.onPressed});

  final bool saving;

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final turns = useAppDraftFab(saving);

    final scheme = Theme.of(context).colorScheme;

    return FloatingActionButton(
      heroTag: null,
      tooltip: "지금 저장",
      onPressed: onPressed,
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
      elevation: 2,
      shape: const CircleBorder(),
      child: RotationTransition(
        turns: turns,
        child: const Icon(LucideIcons600.refreshCw),
      ),
    );
  }
}
