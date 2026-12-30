import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

import "hooks/hooks.dart";
import "widgets/widgets.dart";

/// 성경 선택 (`/bible/select`): 위 탭 성경 · 장 · 절을 차례로 고르고, 탭을 눌러 앞 단계로 돌아갈 수도 있다.
/// 절까지 고르면 닫히고 성경 탭이 그 절을 보여 준다.
class BibleSelectPage extends HookConsumerWidget {
  const BibleSelectPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = useBibleSelectPage(ref);

    final books = page.books.value;

    final book = page.book;

    final chapter = page.chapter;

    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: const AppBackButton(fallback: "/bible"),
        title: const Text("성경 선택"),
        bottom: TabBar(
          controller: page.steps,
          // 눌러도 배경색이 바뀌지 않고, 밑줄은 탭 칸 너비만큼.
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          splashFactory: NoSplash.splashFactory,
          indicatorSize: TabBarIndicatorSize.tab,
          tabs: const [
            Tab(text: "성경"),

            Tab(text: "장"),

            Tab(text: "절"),
          ],
        ),
      ),
      body: books == null || book == null
          ? Center(
              child: page.books.hasError
                  ? AppRetry(message: "성경 목록을 불러오지 못했어요", onRetry: page.refresh)
                  : const CircularProgressIndicator(),
            )
          : TabBarView(
              controller: page.steps,
              children: [
                Column(
                  children: [
                    // 구약·신약은 반반 나눈 버튼. 책 칸과 같은 모양이라 고른 쪽은 검정.
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.lg,
                        AppSpacing.lg,
                        0,
                      ),
                      child: SizedBox(
                        height: 52,
                        child: Row(
                          spacing: AppSpacing.sm,
                          children: [
                            for (final (i, label) in const ["구약", "신약"].indexed)
                              Expanded(
                                child: BibleBookTile(
                                  name: label,
                                  selected: page.testament == i,
                                  onTap: () => page.pickTestament(i),
                                  square: true,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),

                    Expanded(
                      child: TabBarView(
                        controller: page.testaments,
                        children: [
                          BibleBookGrid(
                            books: books.oldTestament,
                            selectedId: book.id,
                            onTap: page.pickBook,
                          ),

                          BibleBookGrid(
                            books: books.newTestament,
                            selectedId: book.id,
                            onTap: page.pickBook,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                BibleNumberGrid(
                  count: book.verseCounts.length,
                  unit: "장",
                  selected: {?chapter},
                  onTap: page.pickChapter,
                ),

                if (chapter == null)
                  Center(child: Text("장을 먼저 골라 주세요", style: text.titleMedium))
                else
                  BibleNumberGrid(
                    // 장이 바뀌면 절 목록을 맨 위부터.
                    key: ValueKey(chapter),
                    count: book.verseCounts[chapter - 1],
                    unit: "절",
                    selected: page.verses,
                    onTap: page.pickVerse,
                  ),
              ],
            ),
    );
  }
}
