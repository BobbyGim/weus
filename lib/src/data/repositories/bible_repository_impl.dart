import "package:riverpod_annotation/riverpod_annotation.dart";

import "package:weus/src/domain/domain.dart";

import "../network/network.dart";

part "bible_repository_impl.g.dart";

/// GET /bible/books, /bible/books/:bookId/chapters/:chapter (개역한글판).
class BibleRepositoryImpl implements BibleRepository {
  const BibleRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<BibleBooks> fetchBooks() async {
    final data = await _api.get("/bible/books") as Map;

    List<BibleBook> books(List rows) => [
      for (final row in rows)
        (
          id: row["id"] as int,
          name: row["name"] as String,
          verseCounts: (row["verseCounts"] as List).cast<int>(),
        ),
    ];

    return (
      oldTestament: books(data["oldTestament"] as List),
      newTestament: books(data["newTestament"] as List),
    );
  }

  @override
  Future<BibleChapter> fetchChapter(int bookId, int chapter) async {
    final data =
        await _api.get("/bible/books/$bookId/chapters/$chapter") as Map;

    return (
      bookId: data["bookId"] as int,
      bookName: data["bookName"] as String,
      chapter: data["chapter"] as int,
      verses: [
        for (final row in data["verses"] as List)
          (verse: row["verse"] as int, text: row["text"] as String),
      ],
      sections: [
        for (final row in data["sections"] as List)
          (
            verse: row["verse"] as int,
            level: row["level"] as int,
            title: row["title"] as String,
          ),
      ],
    );
  }
}

@Riverpod(keepAlive: true)
BibleRepository bibleRepository(Ref ref) =>
    BibleRepositoryImpl(ref.watch(apiClientProvider));
