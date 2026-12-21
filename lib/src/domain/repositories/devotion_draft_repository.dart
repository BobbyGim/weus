import "../entities/entities.dart";

/// 쓰던 QT·PBS 임시본. 기기에만, type마다 하나씩 둔다.
/// 칸 이름(`passage`, `observation` …) → 쓴 글.
abstract interface class DevotionDraftRepository {
  /// 없으면 null.
  Future<Map<String, String>?> read(DevotionType type);

  Future<void> save(DevotionType type, Map<String, String> fields);

  Future<void> clear(DevotionType type);
}
