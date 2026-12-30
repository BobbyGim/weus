import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

import "hooks/hooks.dart";

/// QT 작성: 성경 본문을 고르고 기도 → 읽기 → 관찰 → 묵상 → 적용을 한 칸씩 차례로. 기도 칸은 기도 페이지처럼 시간을 잰다.
/// [id]가 있으면 그 글을 고친다 (상세 화면의 수정).
class QtWritePage extends HookConsumerWidget {
  const QtWritePage({super.key, this.id});

  final int? id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = useQtWritePage(ref, id: id);

    final text = Theme.of(context).textTheme;

    final colors = Theme.of(context).colorScheme;

    final field = form.field;

    if (form.done) {
      return Scaffold(
        body: DevotionDoneView(
          title: form.editing ? "QT를 수정했어요" : "QT 작성을 완료했어요",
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
                  // 지금 하는 칸 이름(기도 → 읽기 → 관찰 → 묵상 → 적용)과 몇 번째인지(숫자와 막대).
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
                    child: form.step == 1
                        // 읽기: 고른 본문을 읽는다.
                        ? BibleReadingView(
                            chapters: form.chapters,
                            loading: form.chaptersLoading,
                          )
                        : field == null
                        // 기도: 기도 페이지와 같은 시계. 눌러도 시작·일시정지.
                        ? Center(
                            child: PrayerDial(
                              time: form.prayer.time,
                              progress: form.prayer.progress,
                              running: form.prayer.running,
                              onTap: form.prayer.toggle,
                            ),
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
                    nextLabel: form.nextLabel,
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
