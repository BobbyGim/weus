import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:lucide_icons_flutter/lucide_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

import "hooks/hooks.dart";

/// 홈 바로가기로 여는 기도: 가운데 지난 시간, 아래 리셋·시작 버튼.
class PrayerPage extends HookConsumerWidget {
  const PrayerPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = usePrayerPage(ref);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: const AppBackButton(fallback: "/"),
        title: const Text("기도"),
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.sm,
            AppSpacing.xl,
            AppSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Center(
                  child: PrayerDial(
                    time: page.time,
                    progress: page.progress,
                    running: page.running,
                    onTap: page.toggle,
                  ),
                ),
              ),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: page.reset,
                      icon: const Icon(LucideIcons.rotateCcw, size: 20),
                      label: const Text("리셋"),
                    ),
                  ),

                  const SizedBox(width: AppSpacing.md),

                  Expanded(
                    child: FilledButton.icon(
                      onPressed: page.toggle,
                      icon: Icon(
                        page.running ? LucideIcons.pause : LucideIcons.play,
                        size: 20,
                      ),
                      label: Text(page.running ? "일시정지" : "시작"),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
