import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";

import "../app/app.dart";
import "bible_wheel.dart";
import "hooks/hooks.dart";

/// QT·PBS 본문 고르기 시트를 띄운다. 고른 본문("요한복음 3:16-18")을 돌려주고, 그냥 닫으면 null.
Future<String?> showBiblePassageSheet(BuildContext context) =>
    showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      // 기본 손잡이는 자리(높이 48)를 많이 차지해, 얇은 손잡이를 직접 그린다.
      showDragHandle: false,
      builder: (_) => const BiblePassageSheet(),
    );

/// 본문 고르기: 성경 → 장 → 절을 휠로 차례로 고른다. 가운데 칸을 누르거나 아래 버튼으로 다음 단계,
/// 아래 이전 버튼으로 앞 단계 (제목 줄 없이 손잡이 아래 바로 휠). 절 단계는 시작 절 ~ 끝 절 휠 두 개다.
class BiblePassageSheet extends HookConsumerWidget {
  const BiblePassageSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sheet = useBiblePassageSheet(ref);

    final book = sheet.book;

    final text = Theme.of(context).textTheme;

    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 아래로 끌어 닫을 수 있다는 손잡이.
          Padding(
            padding: const EdgeInsets.fromLTRB(
              0,
              AppSpacing.md,
              0,
              AppSpacing.sm,
            ),
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.outline,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
            ),
          ),

          SizedBox(
            // 가운데 칸 위아래로 반 칸씩만 보이는 높이 (칸 44 × 2).
            height: 88,
            child: book == null
                ? Center(
                    child: sheet.books.hasError
                        ? AppRetry(
                            message: "성경 목록을 불러오지 못했어요",
                            onRetry: sheet.refresh,
                          )
                        : const CircularProgressIndicator(),
                  )
                : sheet.step < 2
                ? BibleWheel(
                    // 단계마다 휠을 새로 만든다.
                    key: ValueKey(sheet.step),
                    items: sheet.items,
                    controller: sheet.wheel,
                    onChanged: sheet.changed,
                    onTap: sheet.tap,
                  )
                : Row(
                    children: [
                      Expanded(
                        child: BibleWheel(
                          items: sheet.items,
                          controller: sheet.wheel,
                          onChanged: sheet.changed,
                          onTap: sheet.tap,
                        ),
                      ),

                      Text("~", style: text.titleMedium),

                      Expanded(
                        child: BibleWheel(
                          items: sheet.items,
                          controller: sheet.endWheel,
                          onChanged: sheet.endChanged,
                          onTap: sheet.endTap,
                        ),
                      ),
                    ],
                  ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            // 장·절 단계에는 주 버튼 왼쪽에 작은 이전 버튼.
            child: Row(
              children: [
                if (sheet.back != null) ...[
                  OutlinedButton(
                    onPressed: sheet.back,
                    child: const Text("이전"),
                  ),

                  const SizedBox(width: AppSpacing.sm),
                ],

                Expanded(
                  child: FilledButton(
                    onPressed: sheet.next,
                    child: Text(sheet.step < 2 ? "다음" : "${sheet.passage} 넣기"),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
