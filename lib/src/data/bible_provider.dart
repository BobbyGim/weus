import "package:riverpod_annotation/riverpod_annotation.dart";

import "package:weus/src/domain/domain.dart";

import "repositories/repositories.dart";

part "bible_provider.g.dart";

/// 성경 책 목록. 바뀌지 않아 앱이 켜져 있는 동안 한 번만 불러온다.
/// 성경 탭과 본문 화면(이전·다음 장)이 같이 쓴다.
@Riverpod(keepAlive: true)
Future<BibleBooks> bibleBooks(Ref ref) =>
    ref.watch(bibleRepositoryProvider).fetchBooks();

/// 장 하나의 본문. 바뀌지 않아 한 번 본 장은 앱이 켜져 있는 동안 다시 부르지 않는다
/// (전체 1,189장을 다 봐도 몇 MB). 실패하면 화면의 다시 시도가 invalidate한다.
@Riverpod(keepAlive: true)
Future<BibleChapter> bibleChapter(Ref ref, int bookId, int chapter) =>
    ref.watch(bibleRepositoryProvider).fetchChapter(bookId, chapter);
