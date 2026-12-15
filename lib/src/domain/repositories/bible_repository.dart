import "../entities/entities.dart";

abstract interface class BibleRepository {
  /// 구약·신약으로 나눈 66권.
  Future<BibleBooks> fetchBooks();

  /// 그 책에 없는 장이면 `chapter_not_found` [ApiException]을 던진다.
  Future<BibleChapter> fetchChapter(int bookId, int chapter);
}
