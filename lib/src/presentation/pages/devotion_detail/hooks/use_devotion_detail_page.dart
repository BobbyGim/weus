import "package:flutter_hooks/flutter_hooks.dart";
import "package:go_router/go_router.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/data/data.dart";
import "package:weus/src/domain/domain.dart";

import "../view_models/view_models.dart";

/// QT·PBS 상세: 받은 글([data]), 다시 받기([retry]), 수정 화면 열기([edit], 내 글일 때만, 아니면 null).
/// 수정 화면에서 서버 글이 바뀌었을 때만(저장 버튼이든 자동 저장이든) 돌아와서 다시 받는다.
({
  AsyncValue<({Devotion devotion, bool isMine})> data,
  VoidCallback retry,
  VoidCallback? edit,
})
useDevotionDetailPage(WidgetRef ref, int id) {
  final context = useContext();

  final provider = devotionDetailViewModelProvider(id);

  final data = ref.watch(provider);

  final post = data.value;

  final editable = post?.isMine ?? false;

  Future<void> edit() async {
    final before = ref.read(devotionRevisionProvider);

    await context.push("/devotion/$id/edit?type=${post!.devotion.type.name}");

    if (ref.read(devotionRevisionProvider) != before) ref.invalidate(provider);
  }

  return (
    data: data,
    retry: () => ref.invalidate(provider),
    edit: editable ? edit : null,
  );
}
