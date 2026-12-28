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

    return Column(
      children: [
        const AppHeader(),

        Expanded(
          // 달력과 + 버튼이 탭 캡슐(뒤가 비치는 하단 탭) 위에서 끝나게 한다.
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.paddingOf(context).bottom,
            ),
            child: const Stack(
              children: [
                AppEntrance(child: ScheduleCalendar()),

                Positioned(
                  right: AppSpacing.lg,
                  bottom: AppSpacing.lg,
                  child: AppEntrance(index: 1, child: ScheduleAddButton()),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
