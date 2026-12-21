import "dart:convert";

import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:shared_preferences/shared_preferences.dart";

import "package:weus/src/domain/domain.dart";

part "devotion_draft_repository_impl.g.dart";

/// 임시본을 shared_preferences에 JSON 한 줄로 (`devotion_draft_qt`, `devotion_draft_pbs`).
class DevotionDraftRepositoryImpl implements DevotionDraftRepository {
  final _prefs = SharedPreferencesAsync();

  String _key(DevotionType type) => "devotion_draft_${type.name}";

  @override
  Future<Map<String, String>?> read(DevotionType type) async {
    final saved = await _prefs.getString(_key(type));

    if (saved == null) return null;

    return (jsonDecode(saved) as Map<String, dynamic>).cast<String, String>();
  }

  @override
  Future<void> save(DevotionType type, Map<String, String> fields) =>
      _prefs.setString(_key(type), jsonEncode(fields));

  @override
  Future<void> clear(DevotionType type) => _prefs.remove(_key(type));
}

@Riverpod(keepAlive: true)
DevotionDraftRepository devotionDraftRepository(Ref ref) =>
    DevotionDraftRepositoryImpl();
