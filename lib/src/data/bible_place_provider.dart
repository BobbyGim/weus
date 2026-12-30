import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:shared_preferences/shared_preferences.dart";

import "package:weus/src/domain/domain.dart";

part "bible_place_provider.g.dart";

const _bookKey = "bible_book_id";

const _chapterKey = "bible_chapter";

/// 성경 탭에서 보고 있는 곳. 책·장만 기기에 저장해 앱을 다시 켜면 그 장 처음부터 보인다
/// (고른 절은 켜져 있는 동안만). 저장된 게 없으면 창세기 1장.
@Riverpod(keepAlive: true)
class BiblePlaceNotifier extends _$BiblePlaceNotifier {
  final _prefs = SharedPreferencesAsync();

  @override
  Future<BiblePlace> build() async => (
    bookId: await _prefs.getInt(_bookKey) ?? 1,
    chapter: await _prefs.getInt(_chapterKey) ?? 1,
    verses: const <int>{},
  );

  /// 화면은 바로 바꾸고, 저장은 뒤에서 한다.
  Future<void> set(BiblePlace place) async {
    state = AsyncData(place);

    await _prefs.setInt(_bookKey, place.bookId);

    await _prefs.setInt(_chapterKey, place.chapter);
  }
}
