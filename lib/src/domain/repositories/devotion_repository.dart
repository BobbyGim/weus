import "../entities/entities.dart";

abstract interface class DevotionRepository {
  /// 내 [type] 기록을 최신 순으로 [limit]개. 다음 페이지는 직전 응답의 nextCursor를 [cursor]로 넘긴다.
  Future<CursorPage<Devotion>> fetchMine(
    DevotionType type, {
    String? cursor,
    required int limit,
  });

  /// 오늘(한국 날짜) 저장 버튼까지 누른 QT가 있는지. 작성 중인 글은 치지 않는다.
  Future<bool> qtDoneToday();

  /// 이번 PBS 주(관리자가 정한 기간, 없으면 일~토)에 저장 버튼까지 누른 PBS가 있는지.
  Future<bool> pbsDoneThisWeek();

  /// 오늘(한국 날짜)이 드는 PBS 주의 본문("창세기 1:1-31")과 기간(첫날·마지막 날). 관리자가 정하지 않았으면 null.
  Future<({String passage, DateTime start, DateTime end})?> pbsWeek();

  /// 글 한 편. [isMine]이 true일 때만 고칠 수 있다. 없거나 볼 수 없는 글이면 네트워크 오류를 던진다.
  Future<({Devotion devotion, bool isMine})> detail(int id);

  /// 본문만 넣은 새 글을 만들고 서버 id를 돌려준다. 칸은 그 뒤 [update]로 쓴다. 같은 [clientId]로 다시 부르면
  /// (재시도, 쓰던 글 이어 쓰기) 새로 만들지 않고 처음 만든 id를 준다.
  Future<int> create(
    String clientId, {
    required DevotionType type,
    required String passage,
  });

  /// [id] 글 전체를 덮어쓴다 (자동 저장도 이것). [sections]는 그 type의 칸 이름 → 글, 빈 칸은 빼고 넘긴다.
  /// [prayerSeconds]는 QT 기도 시간 (null이면 보내지 않아 서버 값 그대로).
  /// [completed]가 true면 다 쓴 글로 표시한다 (false는 무시, 되돌리지 않는다).
  Future<void> update(
    int id, {
    required DevotionType type,
    required String passage,
    required Map<String, String> sections,
    int? prayerSeconds,
    bool completed = false,
  });
}
