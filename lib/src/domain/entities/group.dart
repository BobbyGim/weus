/// 모임 카테고리 (운동, 독서 …). [id]가 그룹에 저장되는 값이다.
typedef GroupCategory = ({String id, String name});

/// 내가 속한 그룹(모임). [memberCount]는 멤버 수 (owner 포함).
/// [categories]는 [GroupCategory.id] 목록.
/// [pendingRequestCount]는 내가 owner일 때 대기 중인 가입 신청 수 (아니면 0).
typedef Group = ({
  int id,
  String name,
  String description,
  List<String> categories,
  int memberCount,
  int pendingRequestCount,
});

/// 그룹 멤버. 이름과 닉네임은 같은 그룹 멤버에게만 보인다.
typedef GroupMember = ({
  String userId,
  String name,
  String nickname,
  bool isOwner,
  bool isMe,
});

/// 그룹 상세. [inviteCode]는 멤버 누구나 보고 공유할 수 있다.
/// [categories]는 [GroupCategory.id] 목록 (최대 3개).
/// [members]는 owner가 맨 앞. [isPublic]이면 모임 찾기에 보인다.
typedef GroupDetail = ({
  int id,
  String name,
  String description,
  String inviteCode,
  List<String> categories,
  List<String> categoryNames,
  bool isPublic,
  bool isOwner,
  List<GroupMember> members,
});

/// 모임 찾기에서 찾은 공개 그룹. [isMember]면 이미 멤버, [isPending]이면 신청 대기 중.
typedef GroupSearchResult = ({
  int id,
  String name,
  String description,
  List<String> categories,
  int memberCount,
  bool isMember,
  bool isPending,
});

/// 초대 코드로 미리 본 그룹과 내 가입([isMember])·대기 중인 신청([isPending]) 여부.
typedef GroupPreview = ({
  String name,
  String description,
  int memberCount,
  bool isMember,
  bool isPending,
});

/// 내가 넣은, 대기 중인 가입 신청.
typedef MyJoinRequest = ({int id, String groupName, DateTime createdAt});

/// owner에게 들어온, 대기 중인 가입 신청.
typedef JoinRequest = ({
  int id,
  String name,
  String nickname,
  DateTime createdAt,
});

/// 그룹 홈 맨 위: 이름, 카테고리 이름 목록, 멤버 수.
typedef GroupHeader = ({
  String name,
  List<String> categoryNames,
  int memberCount,
});

/// 그룹 홈 게시판 한 줄. [authorName]은 탈퇴한 사람이면 "알 수 없음", [isMine]이면
/// 내가 쓴 글. [commentCount]는 답글을 포함한, 삭제되지 않은 댓글 수.
typedef GroupPostSummary = ({
  int id,
  String title,
  String authorName,
  bool isMine,
  int commentCount,
  DateTime createdAt,
});

/// 글 상세. [authorName]·[isMine]은 [GroupPostSummary]와 같고,
/// [description]은 비어 있을 수 있다.
typedef GroupPost = ({
  int id,
  String authorName,
  bool isMine,
  String title,
  String description,
  DateTime createdAt,
});

/// 무한 스크롤 한 묶음. [nextCursor]를 다음 요청에 넘기고, null이면 끝이다.
typedef CursorPage<T> = ({List<T> items, String? nextCursor});
