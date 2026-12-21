import "package:riverpod_annotation/riverpod_annotation.dart";

import "package:weus/src/domain/domain.dart";

import "../network/network.dart";

part "devotion_repository_impl.g.dart";

/// GET /me/devotions, PUT /me/devotions/:clientId.
class DevotionRepositoryImpl implements DevotionRepository {
  const DevotionRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<CursorPage<Devotion>> fetchMine(
    DevotionType type, {
    String? cursor,
    required int limit,
  }) async {
    final page = await _api.get(
      "/me/devotions",
      query: {"type": type.name, "cursor": cursor, "limit": limit},
    ) as Map<String, dynamic>;

    return (
      items: [
        for (final row in page["items"] as List)
          (
            id: row["id"] as int,
            type: DevotionType.values.byName(row["type"] as String),
            passage: row["passage"] as String,
            meditation: row["meditation"] as String?,
            observation: row["observation"] as String?,
            interpretation: row["interpretation"] as String?,
            application: row["application"] as String?,
            completed: row["completed"] as bool,
            createdAt: DateTime.parse(row["createdAt"] as String),
          ),
      ],
      nextCursor: page["nextCursor"] as String?,
    );
  }

  @override
  Future<void> save(
    String clientId, {
    required DevotionType type,
    required String passage,
    String? meditation,
    String? observation,
    String? interpretation,
    String? application,
    bool completed = false,
  }) => _api.put(
    "/me/devotions/$clientId",
    // 덮어쓰기라 비운 칸도 null로 보내야 서버에서도 지워진다.
    body: {
      "type": type.name,
      "passage": passage,
      "meditation": meditation,
      "observation": observation,
      "interpretation": interpretation,
      "application": application,
      "completed": completed,
    },
  );
}

@Riverpod(keepAlive: true)
DevotionRepository devotionRepository(Ref ref) =>
    DevotionRepositoryImpl(ref.watch(apiClientProvider));
