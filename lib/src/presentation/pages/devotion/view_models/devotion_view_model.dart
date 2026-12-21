import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:weus/src/data/data.dart";
import "package:weus/src/domain/domain.dart";

part "devotion_view_model.g.dart";

const _pageSize = 20;

/// 한 탭(QT·PBS)의 내 기록, 최신 순 20개씩 ([loadMore]로 다음 페이지).
/// [hasMore]: 더 불러올 것이 남았는지, [loadingMore]·[failed]: 다음 페이지 상태.
typedef DevotionList = ({
  List<Devotion> items,
  bool hasMore,
  bool loadingMore,
  bool failed,
});

/// 첫 페이지가 실패하면 네트워크 오류를 던진다.
@riverpod
class DevotionViewModel extends _$DevotionViewModel {
  // 다음 페이지 커서. null이면 끝 (hasMore가 false).
  String? _cursor;

  @override
  Future<DevotionList> build(DevotionType type) async {
    final page = await ref
        .watch(devotionRepositoryProvider)
        .fetchMine(type, limit: _pageSize);

    _cursor = page.nextCursor;

    return (
      items: page.items,
      hasMore: page.nextCursor != null,
      loadingMore: false,
      failed: false,
    );
  }

  /// 당겨서 새로고침·다시 시도·저장하고 돌아왔을 때: 첫 페이지부터 다시 불러온다.
  Future<void> refresh() async {
    ref.invalidateSelf();

    await future;
  }

  // 스크롤할 때마다 불려서, 이미 불러오는 중이거나 끝이면 아무 일 없음.
  Future<void> loadMore() async {
    final current = state.value;

    if (current == null || !current.hasMore || current.loadingMore) return;

    state = AsyncData((
      items: current.items,
      hasMore: true,
      loadingMore: true,
      failed: false,
    ));

    try {
      final next = await ref
          .read(devotionRepositoryProvider)
          .fetchMine(type, cursor: _cursor, limit: _pageSize);

      if (!ref.mounted) return;

      _cursor = next.nextCursor;

      state = AsyncData((
        items: [...current.items, ...next.items],
        hasMore: next.nextCursor != null,
        loadingMore: false,
        failed: false,
      ));
    } catch (_) {
      if (!ref.mounted) return;

      // 목록은 그대로 두고 끝에 다시 시도 버튼을 보여준다.
      state = AsyncData((
        items: current.items,
        hasMore: true,
        loadingMore: false,
        failed: true,
      ));
    }
  }
}
