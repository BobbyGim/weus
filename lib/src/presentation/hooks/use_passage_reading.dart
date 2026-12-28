import "package:flutter_hooks/flutter_hooks.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/data/data.dart";
import "package:weus/src/domain/domain.dart";

// "요한복음 3", "요한복음 3:16", "요한복음 3:16-18", "요한복음 3:16-4:2", "요한복음 3-4".
final _passage = RegExp(r"^(.+?) (\d+)(?::(\d+))?(?:-(?:(\d+):)?(\d+))?$");

/// QT·PBS 읽기: 본문([passage], 위 꼴)의 장들을 그 범위의 절과 소제목만 남겨 받는다.
/// 본문이 바뀔 때만 다시 받고, 성경 탭과 같은 캐시를 써서 한 번 받은 장은 다시 받지 않는다.
/// 본문이 비었거나 알아보지 못하거나 받지 못하면 결과가 null.
AsyncSnapshot<List<BibleChapter>?> usePassageReading(
  WidgetRef ref,
  String passage,
) {
  Future<List<BibleChapter>?> load() async {
    final match = _passage.firstMatch(passage);

    if (match == null) return null;

    final books = await ref.read(bibleBooksProvider.future);

    final book = [
      ...books.oldTestament,
      ...books.newTestament,
    ].where((b) => b.name == match[1]).firstOrNull;

    if (book == null) return null;

    final from = (
      chapter: int.parse(match[2]!),
      verse: int.parse(match[3] ?? "1"),
    );

    // 시작 절이 없으면("3-4") 뒤 숫자는 장이고 그 장 끝까지.
    final to = match[3] == null
        ? (chapter: int.parse(match[5] ?? match[2]!), verse: 999)
        : (
            chapter: int.parse(match[4] ?? match[2]!),
            verse: int.parse(match[5] ?? match[3]!),
          );

    bool inRange(int chapter, int verse) =>
        (chapter > from.chapter ||
            chapter == from.chapter && verse >= from.verse) &&
        (chapter < to.chapter || chapter == to.chapter && verse <= to.verse);

    return [
      for (var c = from.chapter; c <= to.chapter; c++)
        await ref
            .read(bibleChapterProvider(book.id, c).future)
            .then(
              (ch) => (
                bookId: ch.bookId,
                bookName: ch.bookName,
                chapter: ch.chapter,
                verses: [
                  for (final v in ch.verses)
                    if (inRange(c, v.verse)) v,
                ],
                sections: [
                  for (final s in ch.sections)
                    if (inRange(c, s.verse)) s,
                ],
              ),
            ),
    ];
  }

  return useFuture(
    useMemoized(
      () =>
          passage.isEmpty ? Future.value(null) : load().catchError((_) => null),
      [passage],
    ),
  );
}
