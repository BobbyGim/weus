import "../entities/entities.dart";

abstract interface class DevotionRepository {
  /// 내 [type] 기록을 최신 순으로 [limit]개. 다음 페이지는 직전 응답의 nextCursor를 [cursor]로 넘긴다.
  Future<CursorPage<Devotion>> fetchMine(
    DevotionType type, {
    String? cursor,
    required int limit,
  });

  /// [clientId] 한 편을 저장한다. 처음이면 만들고, 있으면 글 전체를 덮어쓴다 (자동 저장도 이것).
  /// 비어 있는 칸은 null로 넘긴다. 저장 버튼이면 [completed]를 true로 (다 쓴 글로 표시, 되돌리지 않는다).
  Future<void> save(
    String clientId, {
    required DevotionType type,
    required String passage,
    String? meditation,
    String? observation,
    String? interpretation,
    String? application,
    bool completed = false,
  });
}
