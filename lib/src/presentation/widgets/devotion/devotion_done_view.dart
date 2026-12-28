import "package:flutter_animate/flutter_animate.dart";
import "package:lottie/lottie.dart";
import "package:lucide_icons_flutter/lucide_icons_600.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";

/// QT·PBS 저장 뒤 작성 화면 자리에 나오는 완료 화면: 가운데 체크 애니메이션, 제목, 본문 범위, 맨 아래 확인 버튼.
/// 애니메이션은 한 번만 재생하고, 제목·본문·버튼은 차례로 아래에서 올라온다.
/// 동작 줄이기가 켜져 있으면 같은 모양의 멈춘 체크 원과 제자리 글자를 보여 준다.
class DevotionDoneView extends StatelessWidget {
  const DevotionDoneView({
    super.key,
    required this.title,
    required this.caption,
    required this.onConfirm,
  });

  final String title;

  final String caption;

  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final text = Theme.of(context).textTheme;

    final still = MediaQuery.disableAnimationsOf(context);

    // [order]번째로 아래에서 살짝 올라오며 나타난다 (체크가 그려지는 동안 시작).
    Widget rise(Widget child, int order) => still
        ? child
        : child
              .animate(delay: (300 + 100 * order).ms)
              .fadeIn(duration: 400.ms, curve: Curves.easeOutCubic)
              .moveY(
                begin: 16,
                end: 0,
                duration: 400.ms,
                curve: Curves.easeOutCubic,
              );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          0,
          AppSpacing.xl,
          AppSpacing.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox.square(
                    dimension: 160,
                    child: still
                        ? Center(
                            child: Container(
                              width: 88,
                              height: 88,
                              decoration: BoxDecoration(
                                color: scheme.primary,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                LucideIcons600.check,
                                size: 44,
                                color: scheme.onPrimary,
                              ),
                            ),
                          )
                        : Lottie.asset(
                            "assets/lottie/devotion_done.json",
                            repeat: false,
                          ),
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // 화면이 바뀌자마자 스크린 리더가 읽는다.
                  rise(
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        style: text.titleLarge!.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    0,
                  ),

                  const SizedBox(height: AppSpacing.sm),

                  rise(
                    Text(
                      caption,
                      textAlign: TextAlign.center,
                      style: text.bodyMedium!.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    1,
                  ),
                ],
              ),
            ),

            rise(
              FilledButton(onPressed: onConfirm, child: const Text("확인")),
              2,
            ),
          ],
        ),
      ),
    );
  }
}
