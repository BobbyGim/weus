import "package:flutter_hooks/flutter_hooks.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

import "hooks/hooks.dart";
import "widgets/widgets.dart";

class HomePage extends HookWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final (:menus, :writes) = useHomePage();

    return Scaffold(
      body: TabScrollReset(
        path: "/",
        child: ListView(
          children: [
            const AppHeader(),

            const SizedBox(height: 8),

            const AppEntrance(child: HomeBannerCarousel()),

            AppEntrance(
              index: 1,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.xl,
                  AppSpacing.lg,
                  0,
                ),
                // 두 칸을 같은 높이로 나란히 둔다.
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.md,
                    children: [
                      for (final w in writes)
                        Expanded(
                          child: HomeWriteCard(
                            icon: w.icon,
                            label: w.label,
                            caption: w.caption,
                            onTap: w.onTap,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),

            AppEntrance(
              index: 2,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: HomeQuickMenu(
                  items: [
                    for (final m in menus)
                      HomeQuickMenuItem(
                        icon: m.icon,
                        label: m.label,
                        onTap: m.onTap,
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }
}
