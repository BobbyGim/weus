import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:weus/src/data/data.dart";
import "package:weus/src/domain/domain.dart";
import "package:weus/src/utils/utils.dart";

part "qt_write_view_model.g.dart";

/// QT 저장(PBS와 같은 테이블, type = qt)과 자동 저장. 상태는 이 글의 clientId: 화면을 열 때 만들거나,
/// 쓰던 글이 있으면 그 글의 clientId를 이어 써서 서버의 같은 기록을 계속 덮어쓴다. 이미 있는 글을 고칠 때는 [edit]으로 연다.
/// 기도 칸에서 잰 기도 시간은 칸들과 함께 "prayerSeconds"(초, 문자열)로 받아 글의 기도 시간으로 저장한다.
@riverpod
class QtWriteViewModel extends _$QtWriteViewModel {
  // 화면을 닫으며 마지막으로 저장할 때는 provider가 이미 정리 중일 수 있어, ref·state 없이 쓰게 잡아 둔다.
  late DevotionDraftRepository _drafts;

  late DevotionRepository _devotions;

  late DevotionRevision _revision;

  late String _clientId;

  // 서버가 준 이 글의 id. 처음 보낼 때 만들어(POST) 받고, 그 뒤로는 이 id로 고친다(PATCH).
  int? _id;

  // 이미 있는 글을 고치는 중이면 true. 그 글은 서버에만 두고, 기기의 쓰던 글(새로 쓰던 QT)은 건드리지 않는다.
  bool _editing = false;

  // 서버 저장을 하나씩 차례로 보낸다 (늦게 도착한 예전 자동 저장이 최신 글을 덮지 않게).
  Future<void> _queue = Future.value();

  @override
  String build() {
    _drafts = ref.watch(devotionDraftRepositoryProvider);

    _devotions = ref.watch(devotionRepositoryProvider);

    _revision = ref.read(devotionRevisionProvider.notifier);

    return _clientId = newUuid();
  }

  // 읽어 둔 쓰던 글의 clientId. 이어 쓰기로 하면([resumeDraft]) 이 글을 계속 덮어쓴다.
  String? _draftClientId;

  /// 저장 버튼을 누르지 않고 나간 글(칸 이름 → 글)이 있으면 돌려준다. 저장한 글은 지워져 없다.
  Future<Map<String, String>?> readDraft() async {
    final draft = await _drafts.read(DevotionType.qt);

    _draftClientId = draft?.remove("clientId");

    return draft;
  }

  /// 쓰던 글을 이어 쓴다: 서버의 그 기록을 계속 덮어쓴다.
  void resumeDraft() {
    final clientId = _draftClientId;

    if (clientId == null || !ref.mounted) return;

    _id = null;

    state = _clientId = clientId;
  }

  /// 이미 있는 글 [id]를 고친다: 그 글을 받아 칸 이름 → 글로 돌려주고, 그 뒤 저장은 모두 이 글을 고친다.
  /// 받지 못하거나 고칠 수 없는 글(남의 글, PBS)이면 null.
  Future<Map<String, String>?> edit(int id) async {
    _editing = true;

    _id = id;

    try {
      final (:devotion, :isMine) = await _devotions.detail(id);

      if (!isMine || devotion.type != DevotionType.qt) return null;

      return {
        "passage": devotion.passage,
        ...devotion.sections,
        if (devotion.prayerSeconds case final s?) "prayerSeconds": "$s",
      };
    } catch (_) {
      return null;
    }
  }

  /// 쓰던 글을 두고 새로 쓴다: 기기의 쓰던 글만 지운다 (서버에 자동 저장된 기록은 목록에 남는다).
  Future<void> discardDraft() => _drafts.clear(DevotionType.qt);

  /// 몇 초마다: 기기에 쓰던 글을 남기고, 본문이 있으면 서버에도 덮어쓴다.
  /// 서버에 저장했으면 true (본문이 없거나 실패하면 false, 다음에 다시 보낸다).
  Future<bool> autosave(Map<String, String> fields) async {
    if (!_editing) {
      await (fields.isEmpty
          ? _drafts.clear(DevotionType.qt)
          : _drafts.save(DevotionType.qt, {...fields, "clientId": _clientId}));
    }

    try {
      return await _send(fields);
    } catch (_) {
      return false;
    }
  }

  /// 저장 버튼: 서버에 다 쓴 글로 저장하고 기기의 쓰던 글을 지운다. 실패하면 네트워크 오류를 던진다.
  Future<void> save(Map<String, String> fields) async {
    await _send(fields, completed: true);

    // 오늘 QT 완료 여부만 다시 받게 한다 (홈 체크). 이미 완료로 받아 뒀으면 다시 받지 않는다.
    // 아무도 안 보고 있으면(exists false) 읽으면 요청이 나가니 읽지 않는다.
    final done = devotionDoneProvider(DevotionType.qt);

    if (ref.mounted &&
        !(ref.read(done.exists) && ref.read(done).value == true)) {
      ref.invalidate(done);
    }

    if (!_editing) await _drafts.clear(DevotionType.qt);
  }

  Future<bool> _send(Map<String, String> fields, {bool completed = false}) {
    final sent = _queue.then((_) => _push(fields, completed: completed));

    _queue = sent.then((_) {}, onError: (_) {});

    return sent;
  }

  Future<bool> _push(
    Map<String, String> fields, {
    required bool completed,
  }) async {
    String? field(String name) {
      final text = fields[name]?.trim();

      return text == null || text.isEmpty ? null : text;
    }

    final passage = field("passage");

    if (passage == null) return false;

    // 이어 쓰는 글이면 같은 clientId로 만들기가 처음 만든 id만 돌려주니, 글은 늘 PATCH로 쓴다.
    final id = _id ??= await _devotions
        .create(_clientId, type: DevotionType.qt, passage: passage)
        .whenComplete(_revision.bump);

    await _devotions.update(
      id,
      type: DevotionType.qt,
      passage: passage,
      sections: {
        for (final s in DevotionType.qt.sections) s.key: ?field(s.key),
      },
      prayerSeconds: int.tryParse(fields["prayerSeconds"] ?? "")
          ?.clamp(0, 86400),
      completed: completed,
    );

    // 서버 글이 바뀌었으니 상세·목록이 돌아올 때 다시 받게 한다.
    _revision.bump();

    return true;
  }
}
