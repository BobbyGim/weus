/// QT 또는 PBS. 서버에는 이름 그대로(`qt`, `pbs`) 보낸다.
/// [sections]는 본문 다음에 쓰는 칸들, 쓰는 순서대로 (key는 서버의 칸 이름, label은 화면에 보이는 이름).
/// QT는 칸 앞에 기도 시간([Devotion.prayerSeconds])이 있다.
enum DevotionType {
  qt([
    (key: "observation", label: "관찰"),
    (key: "meditation", label: "묵상"),
    (key: "application", label: "적용"),
  ]),

  pbs([
    (key: "paragraphs", label: "문단 나누기"),
    (key: "summary", label: "한 줄 요약"),
    (key: "belief", label: "믿어야 할 것"),
    (key: "praise", label: "감사 찬양"),
    (key: "repentance", label: "회개"),
    (key: "petition", label: "간구"),
    (key: "action", label: "즉시 취해야 할 것"),
  ]);

  const DevotionType(this.sections);

  final List<({String key, String label})> sections;
}

/// QT·PBS 한 편. [sections]는 쓴 칸만 (칸 이름 → 글, 빈 칸은 없다).
/// [completed]는 저장 버튼을 눌러 다 쓴 글인지 (false면 자동 저장만 된 작성 중인 글).
/// [prayerSeconds]는 QT에서 기도한 초 (PBS거나 재지 않았으면 null).
typedef Devotion = ({
  int id,
  DevotionType type,
  String passage,
  Map<String, String> sections,
  int? prayerSeconds,
  bool completed,
  DateTime createdAt,
});
