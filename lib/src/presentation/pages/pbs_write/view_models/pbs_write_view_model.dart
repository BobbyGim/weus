import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:weus/src/data/data.dart";
import "package:weus/src/domain/domain.dart";
import "package:weus/src/utils/utils.dart";

part "pbs_write_view_model.g.dart";

/// PBS 저장과 자동 저장. 상태는 이 글의 clientId: 화면을 열 때 만들거나, 쓰던 글이 있으면
/// 그 글의 clientId를 이어 써서 서버의 같은 기록을 계속 덮어쓴다.
@riverpod
class PbsWriteViewModel extends _$PbsWriteViewModel {
  // 화면을 닫으며 마지막으로 저장할 때는 provider가 이미 정리 중일 수 있어, ref·state 없이 쓰게 잡아 둔다.
  late DevotionDraftRepository _drafts;

  late DevotionRepository _devotions;

  late String _clientId;

  // 서버가 준 이 글의 id. 처음 보낼 때 만들어(POST) 받고, 그 뒤로는 이 id로 고친다(PATCH).
  int? _id;

  // 서버 저장을 하나씩 차례로 보낸다 (늦게 도착한 예전 자동 저장이 최신 글을 덮지 않게).
  Future<void> _queue = Future.value();

  @override
  String build() {
    _drafts = ref.watch(devotionDraftRepositoryProvider);

    _devotions = ref.watch(devotionRepositoryProvider);

    return _clientId = newUuid();
  }

  // 읽어 둔 쓰던 글의 clientId. 이어 쓰기로 하면([resumeDraft]) 이 글을 계속 덮어쓴다.
  String? _draftClientId;

  /// 저장 버튼을 누르지 않고 나간 글(칸 이름 → 글)이 있으면 돌려준다. 저장한 글은 지워져 없다.
  Future<Map<String, String>?> readDraft() async {
    final draft = await _drafts.read(DevotionType.pbs);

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

  /// 쓰던 글을 두고 새로 쓴다: 기기의 쓰던 글만 지운다 (서버에 자동 저장된 기록은 목록에 남는다).
  Future<void> discardDraft() => _drafts.clear(DevotionType.pbs);

  /// 몇 초마다: 기기에 쓰던 글을 남기고, 본문이 있으면 서버에도 덮어쓴다.
  /// 서버에 저장했으면 true (본문이 없거나 실패하면 false, 다음에 다시 보낸다).
  Future<bool> autosave(Map<String, String> fields) async {
    await (fields.isEmpty
        ? _drafts.clear(DevotionType.pbs)
        : _drafts.save(DevotionType.pbs, {...fields, "clientId": _clientId}));

    try {
      return await _send(fields);
    } catch (_) {
      return false;
    }
  }

  /// 저장 버튼: 서버에 다 쓴 글로 저장하고 기기의 쓰던 글을 지운다. 실패하면 네트워크 오류를 던진다.
  Future<void> save(Map<String, String> fields) async {
    await _send(fields, completed: true);

    await _drafts.clear(DevotionType.pbs);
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
    final id = _id ??= await _devotions.create(
      _clientId,
      type: DevotionType.pbs,
      passage: passage,
    );

    await _devotions.update(
      id,
      passage: passage,
      observation: field("observation"),
      interpretation: field("interpretation"),
      application: field("application"),
      completed: completed,
    );

    return true;
  }
}
