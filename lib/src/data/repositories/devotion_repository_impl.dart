import "package:riverpod_annotation/riverpod_annotation.dart";

import "package:weus/src/domain/domain.dart";

import "../network/network.dart";

part "devotion_repository_impl.g.dart";

/// GET /me/devotions, GET /me/devotions/qt/today, GET /me/devotions/pbs/this-week, GET /pbs/week,
/// POST /me/devotions, PATCH /devotions/:id.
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
  Future<bool> qtDoneToday() async {
    final res =
        await _api.get("/me/devotions/qt/today") as Map<String, dynamic>;

    return res["done"] as bool;
  }

  @override
  Future<bool> pbsDoneThisWeek() async {
    final res =
        await _api.get("/me/devotions/pbs/this-week") as Map<String, dynamic>;

    return res["done"] as bool;
  }

  @override
  Future<({String passage, DateTime start, DateTime end})?> pbsWeek() async {
    final week = await _api.get("/pbs/week") as Map<String, dynamic>?;

    if (week == null) return null;

    // 날짜는 "2026-12-21" 형식이라 시간 없이 그 날로 읽힌다.
    return (
      passage: week["passage"] as String,
      start: DateTime.parse(week["startDate"] as String),
      end: DateTime.parse(week["endDate"] as String),
    );
  }

  @override
  Future<int> create(
    String clientId, {
    required DevotionType type,
    required String passage,
    String? meditation,
    String? observation,
    String? interpretation,
    String? application,
    bool completed = false,
  }) async {
    final res = await _api.post(
      "/me/devotions",
      body: {
        "clientId": clientId,
        "type": type.name,
        "passage": passage,
        "meditation": meditation,
        "observation": observation,
        "interpretation": interpretation,
        "application": application,
        "completed": completed,
      },
    ) as Map<String, dynamic>;

    return res["id"] as int;
  }

  @override
  Future<void> update(
    int id, {
    required String passage,
    String? meditation,
    String? observation,
    String? interpretation,
    String? application,
    bool completed = false,
  }) => _api.patch(
    "/devotions/$id",
    // 칸을 다 보낸다: 비운 칸도 null로 보내야 서버에서도 지워진다.
    body: {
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

/// 이번 PBS 주의 본문과 기간 (관리자가 정하지 않았으면 null). 홈 카드와 PBS 작성의 "금주 PBS 하기"가 같이 쓴다:
/// 홈 탭이 보고 있는 동안은 받아 둔 값을 그대로 써서 다시 부르지 않는다.
@riverpod
Future<({String passage, DateTime start, DateTime end})?> pbsWeek(Ref ref) =>
    ref.watch(devotionRepositoryProvider).pbsWeek();

/// 다 썼는지: QT는 오늘, PBS는 이번 주. 여러 화면이 같이 본다 (홈이 보여 주고, 작성 화면이
/// 저장하면 그 종류만 invalidate해서 그쪽 요청만 다시 나간다).
@riverpod
Future<bool> devotionDone(Ref ref, DevotionType type) {
  final devotions = ref.watch(devotionRepositoryProvider);

  return switch (type) {
    DevotionType.qt => devotions.qtDoneToday(),
    DevotionType.pbs => devotions.pbsDoneThisWeek(),
  };
}
