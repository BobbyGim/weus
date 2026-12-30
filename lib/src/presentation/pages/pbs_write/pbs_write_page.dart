import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

import "hooks/hooks.dart";

/// PBS 작성: 본문을 고르고 읽은 뒤 일곱 칸(문단 나누기 … 즉시 취해야 할 것)을 한 칸씩 차례로.
/// [id]가 있으면 그 글을 고친다 (상세 화면의 수정).
class PbsWritePage extends HookConsumerWidget {
  const PbsWritePage({super.key, this.id});

  final int? id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = usePbsWritePage(ref, id: id);

    final text = Theme.of(context).textTheme;

    final colors = Theme.of(context).colorScheme;

    final field = form.field;

    if (form.done) {
      return Scaffold(
        body: DevotionDoneView(
          title: form.editing ? "PBS를 수정했어요" : "PBS 작성을 완료했어요",
          caption: form.passage,
          onConfirm: form.close,
        ),
      );
    }

    // 버튼은 맨 아래에 고정(키보드가 올라오면 키보드 바로 위), 입력칸이 남는 높이를 채운다.
    return AppLeaveGuard(
      dirty: form.passage.isNotEmpty,
      title: "정말 나가시겠어요?",
      message: "지금까지 쓴 내용은 자동으로 저장돼요.",
      // 로딩으로 덮인 동안은 뒤로가기 버튼처럼 밀기도 받지 않는다.
      swipe: !form.sending && !form.loading,
      child: AppLoadingOverlay(
        loading: form.sending || form.loading,
        label: form.loading ? "불러오는 중" : "저장하는 중",
        child: Scaffold(
          // 맨 아래 이전·다음 버튼(높이 50 + 아래 여백 16) 위에 뜨게 올린다.
          floatingActionButton: Padding(
            padding: const EdgeInsets.only(bottom: 64),
            child: AppDraftFab(
              saving: form.draftSaving,
              onPressed: form.saveDraft,
            ),
          ),
          appBar: AppBar(
            centerTitle: true,
            leading: const AppBackButton(fallback: "/"),
            // 고른 본문. 누르면 시트에서 다시 고른다 (새로 쓸 때는 열자마자 시트가 뜬다).
            title: DevotionPassageTitle(
              passage: form.passage,
              onPick: form.pickPassage,
            ),
          ),
          // 버튼 아래는 홈 표시줄 영역만 띄우고, 그 영역이 없으면(키보드가 올라오면) 16만 띄운다.
          body: SafeArea(
            top: false,
            minimum: const EdgeInsets.only(bottom: AppSpacing.lg),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.sm,
                AppSpacing.xl,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 지금 하는 칸 이름(읽기 → 문단 나누기 → … → 즉시 취해야 할 것)과 몇 번째인지(숫자와 막대).
                  Row(
                    children: [
                      Expanded(
                        child: Text(form.label, style: text.titleMedium),
                      ),

                      Text(
                        "${form.step + 1} / ${form.total}",
                        style: text.labelMedium!.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.sm),

                  DevotionStepBar(step: form.step, total: form.total),

                  const SizedBox(height: AppSpacing.xl),

                  Expanded(
                    child: field == null
                        // 읽기: 고른 본문을 소제목과 함께 읽는다.
                        ? BibleReadingView(
                            chapters: form.chapters,
                            loading: form.chaptersLoading,
                          )
                        // 칸마다 key가 달라 새로 만들어진다. 키보드는 칸을 눌러야 올라온다.
                        : DevotionField(
                            key: ValueKey(form.step),
                            input: field.input,
                            hint: field.hint,
                          ),
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  DevotionStepButtons(
                    onPrev: form.prev,
                    onNext: form.next,
                    nextLabel: form.last ? "저장" : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
