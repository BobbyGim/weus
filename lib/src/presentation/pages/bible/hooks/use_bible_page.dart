import "package:flutter_hooks/flutter_hooks.dart";
import "package:go_router/go_router.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/data/data.dart";
import "package:weus/src/domain/domain.dart";

typedef _Nav = ({String label, VoidCallback? onTap});

/// 성경 탭: 기기에 저장된 마지막 곳([biblePlaceProvider])의 장 본문.
/// [chapter]는 저장된 곳을 읽는 동안 null. [title]은 "창세기 1장". [error]는 본문을 못 받았을 때 안내.
/// [openPicker]는 성경 선택 화면을 연다. 거기서 절까지 고르면 그곳으로 바뀌고 저장된다.
/// 거기서 고른 절은 [verseKey]를 단 줄로 스크롤해 강조하고, 이전·다음 장으로 넘기면 맨 위부터.
/// [verses]는 강조된 절들. [tapVerse]는 본문에서 누른 절을 더하거나 뺀다 (스크롤은 그대로).
/// [sectionsAt]은 절 번호 → 그 절 위에 붙는 소제목들.
/// [prev]·[next]는 이전·다음 장 (없으면 null). 성경 목록을 받기 전에는 어디로 갈지 몰라 onTap이 null이다.
({
  AsyncValue<BibleChapter>? chapter,
  String title,
  String? error,
  Set<int> verses,
  void Function(int verse) tapVerse,
  Map<int, List<({int verse, int level, String title})>> sectionsAt,
  ScrollController scroll,
  GlobalKey verseKey,
  VoidCallback openPicker,
  VoidCallback refresh,
  _Nav? prev,
  _Nav? next,
})
useBiblePage(WidgetRef ref) {
  final context = useContext();

  final scroll = useScrollController();

  final verseKey = useMemoized(GlobalKey.new);

  final place = ref.watch(biblePlaceProvider).value;

  final data = place == null
      ? null
      : ref.watch(bibleChapterProvider(place.bookId, place.chapter));

  final books = ref.watch(bibleBooksProvider).value;
  final all = books == null
      ? const <BibleBook>[]
      : [...books.oldTestament, ...books.newTestament];

  final index = place == null
      ? -1
      : all.indexWhere((b) => b.id == place.bookId);

  final book = index < 0 ? null : all[index];

  _Nav nav(BibleBook b, int c) => (
    label: "${b.name} $c장",
    onTap: () => ref.read(biblePlaceProvider.notifier).set((
      bookId: b.id,
      chapter: c,
      verses: const <int>{},
    )),
  );

  _Nav? prev;

  _Nav? next;

  // 책 경계를 넘어간다 (창세기 1장 앞, 요한계시록 끝 뒤는 없음).
  if (place != null && book != null) {
    if (place.chapter > 1) {
      prev = nav(book, place.chapter - 1);
    } else if (index > 0) {
      prev = nav(all[index - 1], all[index - 1].verseCounts.length);
    }

    if (place.chapter < book.verseCounts.length) {
      next = nav(book, place.chapter + 1);
    } else if (index < all.length - 1) {
      next = nav(all[index + 1], 1);
    }
  } else {
    // 성경 목록을 기다리는 동안에도 버튼 자리는 보인다. 창세기 1장이면 앞 장이 없어 이전은 비운다.
    const waiting = (label: "", onTap: null);

    next = waiting;

    if (place != null && (place.bookId, place.chapter) != (1, 1)) {
      prev = waiting;
    }
  }

  final loaded = data?.hasValue ?? false;

  // 본문에서 눌러 바뀐 곳. 이미 보고 있는 절이라 스크롤하지 않는다.
  final tapped = useRef<BiblePlace?>(null);

  // 본문이 그려진 다음 프레임에: 고른 절이 있으면 화면 위쪽 1/4쯤 오게, 없으면 맨 위로.
  useEffect(() {
    if (!loaded || place == null) return null;

    final byTap = tapped.value == place;

    tapped.value = null;

    if (byTap) return null;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = verseKey.currentContext;

      if (place.verses.isNotEmpty && target != null) {
        Scrollable.ensureVisible(
          target,
          alignment: 0.25,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
        );
      } else if (scroll.hasClients) {
        scroll.jumpTo(0);
      }
    });

    return null;
  }, [loaded, place?.bookId, place?.chapter, place?.verses]);

  final name = book?.name ?? data?.value?.bookName;

  // 서버가 준 순서(같은 절이면 큰 단락 → 작은 단락)를 지키며 절별로 묶는다.
  final sectionsAt = <int, List<({int verse, int level, String title})>>{};

  for (final s in data?.value?.sections ?? const []) {
    (sectionsAt[s.verse] ??= []).add(s);
  }

  return (
    chapter: data,
    title: name == null || place == null ? "성경" : "$name ${place.chapter}장",
    // 서버가 거절했으면 그 문구(예: 없는 장이에요), 연결 실패 등은 공통 문구.
    error: switch (data?.error) {
      null => null,
      ApiException(:final message) => message,
      _ => "본문을 불러오지 못했어요",
    },
    verses: place?.verses ?? const {},
    tapVerse: (v) {
      if (place == null) return;

      final next = (
        bookId: place.bookId,
        chapter: place.chapter,
        verses: place.verses.contains(v)
            ? place.verses.difference({v})
            : {...place.verses, v},
      );

      tapped.value = next;

      ref.read(biblePlaceProvider.notifier).set(next);
    },
    sectionsAt: sectionsAt,
    scroll: scroll,
    verseKey: verseKey,
    // 성경 선택 화면이 위치를 바꾸고 닫힌다 (목록을 못 받았으면 그 화면이 알린다).
    openPicker: () => context.go("/bible/select"),
    refresh: () {
      ref.invalidate(bibleBooksProvider);

      if (place != null) {
        ref.invalidate(bibleChapterProvider(place.bookId, place.chapter));
      }
    },
    prev: prev,
    next: next,
  );
}
