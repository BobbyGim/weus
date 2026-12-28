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

  /// 새 글을 만들고 서버 id를 돌려준다. 같은 [clientId]로 다시 부르면(재시도, 쓰던 글 이어 쓰기)
  /// 새로 만들지 않고 처음 만든 id를 준다. 비어 있는 칸은 null로 넘긴다.
  /// 저장 버튼이면 [completed]를 true로 (다 쓴 글로 표시, 되돌리지 않는다).
  Future<int> create(
    String clientId, {
    required DevotionType type,
    required String passage,
    String? meditation,
    String? observation,
    String? interpretation,
    String? application,
    bool completed = false,
  });

  /// [id] 글 전체를 덮어쓴다 (자동 저장도 이것). 비어 있는 칸은 null로 넘긴다.
  /// [completed]가 true면 다 쓴 글로 표시한다 (false는 무시, 되돌리지 않는다).
  Future<void> update(
    int id, {
    required String passage,
    String? meditation,
    String? observation,
    String? interpretation,
    String? application,
    bool completed = false,
  });
}
