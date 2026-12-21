/// QT 또는 PBS. 서버에는 이름 그대로(`qt`, `pbs`) 보낸다.
enum DevotionType { qt, pbs }

/// QT·PBS 한 편. QT는 [meditation]·[application], PBS는 [observation]·[interpretation]·[application]을 쓰고,
/// 쓰지 않은 칸은 null. [completed]는 저장 버튼을 눌러 다 쓴 글인지 (false면 자동 저장만 된 작성 중인 글).
typedef Devotion = ({
  int id,
  DevotionType type,
  String passage,
  String? meditation,
  String? observation,
  String? interpretation,
  String? application,
  bool completed,
  DateTime createdAt,
});
