import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

import "hooks/hooks.dart";
import "widgets/widgets.dart";

class SchedulePage extends HookConsumerWidget {
  const SchedulePage({super.key, this.add = false});

  /// true면 열자마자 일정 등록 시트를 띄운다 (`/schedule?add=1`, 홈 바로가기·딥링크).
  final bool add;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schedule = useSchedulePage(ref, add: add);

    // 달력은 화면을 꽉 채워 스크롤이 없으니 헤더는 맨 위에 그냥 둔다.
    if (schedule.loading) {
      return const Column(
        children: [
          AppHeader(),

          Expanded(child: Center(child: CircularProgressIndicator())),
        ],
      );
    }

    final scheme = Theme.of(context).colorScheme;

    final text = Theme.of(context).textTheme;

    return Column(
      children: [
        const AppHeader(),

        if (schedule.retryShared case final retry?)
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.xl),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    "공동일정을 불러오지 못했어요",
                    style: text.bodyMedium!.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),

                TextButton(onPressed: retry, child: const Text("다시 시도")),
              ],
            ),
          ),

        const Expanded(
          child: Stack(
            children: [
              AppEntrance(path: "/schedule", child: ScheduleCalendar()),

              Positioned(
                right: AppSpacing.lg,
                bottom: AppSpacing.lg,
                child: AppEntrance(
                  path: "/schedule",
                  index: 1,
                  child: ScheduleAddButton(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
