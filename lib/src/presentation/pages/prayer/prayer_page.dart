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

    final scheme = Theme.of(context).colorScheme;

    final text = Theme.of(context).textTheme;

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
                  // 시계를 눌러도 시작·일시정지. 읽기 프로그램이 매 초 읽지 않게 숫자는 빼고 버튼으로만 알린다.
                  child: Semantics(
                    button: true,
                    label: page.running ? "일시정지" : "시작",
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: page.toggle,
                      child: ExcludeSemantics(
                        child: SizedBox.square(
                          dimension: 280,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // 1분마다 한 바퀴 차고 다시 비워진다.
                              Positioned.fill(
                                child: CircularProgressIndicator(
                                  value: page.progress,
                                  strokeWidth: 10,
                                  strokeCap: StrokeCap.round,
                                  color: scheme.primary,
                                  backgroundColor: scheme.primaryContainer,
                                ),
                              ),

                              Text(
                                page.time,
                                style: text.displayLarge!.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: page.running
                                      ? scheme.onSurface
                                      : scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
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
