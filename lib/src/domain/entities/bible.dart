/// 성경 한 권. [id]는 1 창세기 … 39 말라기(구약), 40 마태복음 … 66 요한계시록(신약).
/// [verseCounts]는 장마다 절 개수라 길이가 장 개수다.
typedef BibleBook = ({int id, String name, List<int> verseCounts});

/// 구약 39권, 신약 27권 (각각 순서대로).
typedef BibleBooks = ({
  List<BibleBook> oldTestament,
  List<BibleBook> newTestament,
});

/// 장 하나의 본문. [verses]는 1절부터 순서대로.
/// [sections]는 단락 소제목: [verse]절 위에 붙고, [level] 1은 큰 단락, 2는 그 안의 작은 단락.
/// 같은 절에 여럿이면 목록 순서대로 위에서 아래로.
typedef BibleChapter = ({
  int bookId,
  String bookName,
  int chapter,
  List<({int verse, String text})> verses,
  List<({int verse, int level, String title})> sections,
});

/// 성경 탭에서 보고 있는 곳. [verses]는 강조할 절들 (없으면 빈 묶음).
typedef BiblePlace = ({int bookId, int chapter, Set<int> verses});
