import "package:material_ui/material_ui.dart";
import "package:weus/src/domain/domain.dart";
import "package:weus/src/presentation/theme/theme.dart";

import "bible_section_title.dart";
import "bible_verse_row.dart";

/// QT·PBS 읽기: 본문의 절들을 성경 탭과 같은 모양으로, 절 위의 소제목과 함께 보여 준다 (읽기만, 저장하지 않는다).
/// 여러 장에 걸치면 장마다 "책 N장"을 붙인다. 받는 중이면([loading]) 로딩, 받지 못하면([chapters] null) 안내 문구.
class BibleReadingView extends StatelessWidget {
  const BibleReadingView({
    super.key,
    required this.chapters,
    required this.loading,
  });

  final List<BibleChapter>? chapters;

  final bool loading;

  @override
  Widget build(BuildContext context) {
    final chapters = this.chapters;

    if (loading) return const Center(child: CircularProgressIndicator());

    if (chapters == null || chapters.every((c) => c.verses.isEmpty)) {
      return Center(
        child: Text(
          "본문을 불러오지 못했어요\n성경 탭에서 읽고 다음으로 넘어가 주세요",
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium!
              .copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      );
    }

    final many = chapters.length > 1;

    return ListView(
      children: [
        for (final (i, c) in chapters.indexed) ...[
          if (many)
            BibleSectionTitle(
              level: 1,
              title: "${c.bookName} ${c.chapter}장",
              first: i == 0,
            ),

          for (final v in c.verses) ...[
            // 이 절에서 시작하는 소제목들 (큰 단락 → 작은 단락 순).
            for (final s in c.sections.where((s) => s.verse == v.verse))
              BibleSectionTitle(
                level: s.level,
                title: s.title,
                first: !many && i == 0 && v == c.verses.first,
              ),

            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: BibleVerseRow(verse: v.verse, text: v.text),
            ),
          ],
        ],

        const SizedBox(height: AppSpacing.xl),
      ],
    );
  }
}
