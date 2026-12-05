import "package:riverpod_annotation/riverpod_annotation.dart";

import "package:weus/src/domain/domain.dart";

import "../network/network.dart";

part "group_repository_impl.g.dart";

/// 서버의 그룹·가입 신청·글 API. 멤버인지, 그룹장인지는 서버가 확인한다.
class GroupRepositoryImpl implements GroupRepository {
  const GroupRepositoryImpl(this._api);

  final ApiClient _api;

  /// 서버가 업무 규칙으로 거절하면(4xx) 서버 문구 그대로 [GroupFailure]를 던진다.
  /// 401·5xx는 그대로 올려 네트워크 오류처럼 다룬다.
  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on ApiException catch (e) {
      if (e.status == 401 || e.status >= 500) rethrow;

      throw GroupFailure(e.message);
    }
  }

  Future<dynamic> _get(String path, [Map<String, Object?>? query]) =>
      _guard(() => _api.get(path, query: query));

  Future<dynamic> _post(String path, [Object? body]) =>
      _guard(() => _api.post(path, body: body));

  Future<dynamic> _delete(String path) => _guard(() => _api.delete(path));

  /// 404면 null (없는 것과 권한 없는 것을 서버가 구분하지 않는다).
  Future<dynamic> _getOrNull(String path) async {
    try {
      return await _api.get(path);
    } on ApiException catch (e) {
      if (e.status == 404) return null;

      rethrow;
    }
  }

  static CursorPage<T> _page<T>(
    Map<String, dynamic> page,
    T Function(Map<String, dynamic>) item,
  ) => (
    items: [for (final row in page["items"] as List) item(row)],
    nextCursor: page["nextCursor"] as String?,
  );

  static GroupSearchResult _searchResult(Map<String, dynamic> row) => (
    id: row["id"] as int,
    name: row["name"] as String,
    description: row["description"] as String,
    categories: (row["categories"] as List).cast<String>(),
    memberCount: row["memberCount"] as int,
    isMember: row["isMember"] as bool,
    isPending: row["isPending"] as bool,
  );

  @override
  Future<List<GroupCategory>> fetchCategories() async => [
    for (final row in await _get("/groups/categories") as List)
      (id: row["id"] as String, name: row["name"] as String),
  ];

  @override
  Future<CursorPage<Group>> fetchMine({
    String? cursor,
    required int limit,
  }) async => _page(
    await _get("/groups/mine", {"cursor": cursor, "limit": limit}),
    (row) => (
      id: row["id"] as int,
      name: row["name"] as String,
      description: row["description"] as String,
      categories: (row["categories"] as List).cast<String>(),
      memberCount: row["memberCount"] as int,
      pendingRequestCount: row["pendingRequestCount"] as int,
    ),
  );

  // 멤버는 그룹장이 맨 앞으로 온다.
  @override
  Future<GroupDetail> fetchDetail(int groupId) async {
    final row = await _get("/groups/$groupId") as Map<String, dynamic>;

    final members = [
      for (final m in row["members"] as List)
        (
          userId: m["userId"] as String,
          name: m["name"] as String? ?? "알 수 없음",
          nickname: m["nickname"] as String? ?? "",
          isOwner: m["isOwner"] as bool,
          isMe: m["isMe"] as bool,
        ),
    ];

    return (
      id: row["id"] as int,
      name: row["name"] as String,
      description: row["description"] as String,
      inviteCode: row["inviteCode"] as String,
      categories: (row["categories"] as List).cast<String>(),
      isPublic: row["isPublic"] as bool,
      isOwner: row["isOwner"] as bool,
      members: members,
    );
  }

  @override
  Future<int> create({
    required String name,
    required String description,
    required List<String> categories,
    required bool isPublic,
    required String clientId,
  }) async =>
      (await _post("/groups", {
            "name": name,
            "description": description,
            "categories": categories,
            "isPublic": isPublic,
            "clientId": clientId,
          }))["id"]
          as int;

  @override
  Future<void> update(
    int groupId, {
    required String name,
    required String description,
    required List<String> categories,
  }) => _guard(
    () => _api.patch(
      "/groups/$groupId",
      body: {
        "name": name,
        "description": description,
        "categories": categories,
      },
    ),
  );

  @override
  Future<void> setPublic(int groupId, bool isPublic) => _guard(
    () => _api.patch("/groups/$groupId", body: {"isPublic": isPublic}),
  );

  @override
  Future<CursorPage<GroupSearchResult>> search(
    String query, {
    String? category,
    String? cursor,
    required int limit,
  }) async => _page(
    await _get("/groups/search", {
      "query": query,
      "category": category,
      "cursor": cursor,
      "limit": limit,
    }),
    _searchResult,
  );

  @override
  Future<GroupPreview?> preview(String code) async {
    try {
      final row = await _api.get("/groups/preview", query: {"code": code});

      return (
        name: row["name"] as String,
        description: row["description"] as String,
        memberCount: row["memberCount"] as int,
        isMember: row["isMember"] as bool,
        isPending: row["isPending"] as bool,
      );
    } on ApiException catch (e) {
      if (e.code == "group_not_found") return null;

      rethrow;
    }
  }

  @override
  Future<void> requestJoin(String code) =>
      _post("/join-requests", {"code": code});

  @override
  Future<GroupSearchResult?> fetchPublicGroup(int groupId) async {
    final row = await _getOrNull("/groups/$groupId/public");

    return row == null ? null : _searchResult(row);
  }

  @override
  Future<void> requestJoinPublic(int groupId) =>
      _post("/groups/$groupId/join-requests");

  @override
  Future<List<MyJoinRequest>> fetchMyJoinRequests() async => [
    for (final row in await _get("/join-requests/mine") as List)
      (
        id: row["id"] as int,
        groupName: row["groupName"] as String,
        createdAt: DateTime.parse(row["createdAt"] as String),
      ),
  ];

  @override
  Future<void> cancelJoinRequestForGroup(int groupId) =>
      _delete("/groups/$groupId/join-requests/mine");

  @override
  Future<void> cancelJoinRequest(int requestId) =>
      _delete("/join-requests/$requestId");

  @override
  Future<List<JoinRequest>> fetchJoinRequests(int groupId) async => [
    for (final row in await _get("/groups/$groupId/join-requests") as List)
      (
        id: row["id"] as int,
        name: row["name"] as String,
        nickname: row["nickname"] as String,
        createdAt: DateTime.parse(row["createdAt"] as String),
      ),
  ];

  @override
  Future<void> approveJoinRequest(int requestId) =>
      _post("/join-requests/$requestId/approve");

  @override
  Future<void> rejectJoinRequest(int requestId) =>
      _post("/join-requests/$requestId/reject");

  @override
  Future<void> leave(int groupId) => _post("/groups/$groupId/leave");

  @override
  Future<void> removeMember(int groupId, String userId) =>
      _delete("/groups/$groupId/members/$userId");

  // 첫 페이지는 그룹 정보와 글 목록을 동시에 부른다.
  @override
  Future<({GroupHeader? header, CursorPage<GroupPostSummary> posts})>
  fetchGroupHome(int groupId, {String? cursor, required int limit}) async {
    final (group, posts) = await (
      cursor == null ? _get("/groups/$groupId") : Future.value(),
      _get("/groups/$groupId/posts", {"cursor": cursor, "limit": limit}),
    ).wait;

    return (
      header: group == null
          ? null
          : (
              name: group["name"] as String,
              categories: (group["categories"] as List).cast<String>(),
              memberCount: group["memberCount"] as int,
            ),
      posts: _page(
        posts,
        (row) => (
          id: row["id"] as int,
          title: row["title"] as String,
          authorName: row["authorName"] as String? ?? "알 수 없음",
          isMine: row["isMine"] as bool,
          commentCount: row["commentCount"] as int,
          createdAt: DateTime.parse(row["createdAt"] as String),
        ),
      ),
    );
  }

  @override
  Future<GroupPost?> fetchPost(int groupId, int postId) async {
    final row = await _getOrNull("/groups/$groupId/posts/$postId");

    if (row == null) return null;

    return (
      id: row["id"] as int,
      authorName: row["authorName"] as String? ?? "알 수 없음",
      isMine: row["isMine"] as bool,
      title: row["title"] as String,
      description: row["description"] as String,
      createdAt: DateTime.parse(row["createdAt"] as String),
    );
  }

  @override
  Future<void> createPost(
    int groupId, {
    required String title,
    required String description,
    required String clientId,
  }) => _post("/groups/$groupId/posts", {
    "title": title,
    "description": description,
    "clientId": clientId,
  });
}

@Riverpod(keepAlive: true)
GroupRepository groupRepository(Ref ref) =>
    GroupRepositoryImpl(ref.watch(apiClientProvider));
