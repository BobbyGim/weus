import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

import "hooks/hooks.dart";
import "widgets/widgets.dart";

/// 성경 탭: 마지막으로 고른 장 본문. 위 "창세기 1장 ▾"로 책·장·절을 고르고,
/// 아래 줄로 이전·다음 장으로 넘어간다. 고른 곳은 기기에 저장돼 다시 켜도 그대로다.
class BiblePage extends HookConsumerWidget {
  const BiblePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = useBiblePage(ref);

    final scheme = Theme.of(context).colorScheme;

    final text = Theme.of(context).textTheme;

    final data = page.chapter;

    final verses = data?.value?.verses;

    return Column(
      children: [
        Expanded(
          child: CustomScrollView(
            controller: page.scroll,
            slivers: [
              // 로고 대신 "출애굽기 13장 ▾"가 헤더다. 다른 탭 로고와 같은 높이(56)·왼쪽(16)이고
              // (버튼 안쪽 여백 4 + 12), 스크롤해도 맨 위에 붙어 남는다.
              SliverAppBar(
                pinned: true,
                primary: false,
                automaticallyImplyLeading: false,
                // 다른 탭 로고처럼 왼쪽에 둔다 (테마는 가운데).
                centerTitle: false,
                titleSpacing: AppSpacing.md,
                title: BibleTitleButton(
                  title: page.title,
                  onTap: page.openPicker,
                ),
                // 다른 탭 헤더와 같은 자리의 마이페이지 버튼 (여백은 appBarTheme).
                actions: const [AppProfileButton()],
              ),

              if (verses == null)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: page.error == null
                        ? const CircularProgressIndicator()
                        : AppRetry(message: page.error!, onRetry: page.refresh),
                  ),
                )
              else
                // 고른 절로 스크롤하려면 그 줄이 그려져 있어야 해서 한 장을 다 그린다 (최대 176절).
                SliverPadding(
                  // 절 줄 안쪽 8을 더해 본문이 화면 가장자리에서 20.
                  // 아래는 탭 캡슐(뒤가 비치는 하단 탭) 높이만큼 더 띄운다.
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.sm,
                    AppSpacing.md,
                    AppSpacing.xxxl + MediaQuery.paddingOf(context).bottom,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final v in verses) ...[
                          // 이 절에서 시작하는 소제목들 (큰 단락 → 작은 단락 순).
                          for (final s in page.sectionsAt[v.verse] ?? const [])
                            BibleSectionTitle(
                              level: s.level,
                              title: s.title,
                              first: s.verse == 1,
                            ),

                          Padding(
                            padding: const EdgeInsets.only(bottom: 2),
                            child: BibleVerseRow(
                              key: v.verse == page.verses.firstOrNull
                                  ? page.verseKey
                                  : null,
                              verse: v.verse,
                              text: v.text,
                              focused: page.verses.contains(v.verse),
                              onTap: () => page.tapVerse(v.verse),
                            ),
                          ),
                        ],

                        const SizedBox(height: AppSpacing.xxxl),

                        // 서버(개역한글판) 출처 표기. 장 끝을 알리는 자리이기도 하다.
                        Text(
                          "성경전서 개역한글판 · 대한성서공회",
                          textAlign: TextAlign.center,
                          style: text.bodySmall!.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),

        BibleChapterNav(
          prevLabel: page.prev?.label,
          nextLabel: page.next?.label,
          onPrev: page.prev?.onTap,
          onNext: page.next?.onTap,
        ),
      ],
    );
  }
}
