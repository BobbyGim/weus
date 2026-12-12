import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";

import "group_thumbnail.dart";

/// 모임 목록 한 줄 (내 모임, 모임 찾기). 왼쪽에 썸네일, 오른쪽에 제목·소개·인원 (카테고리는 상세에서만). [badge]가 있으면 인원 옆에 붙인다 (예: 참여 중).
class GroupCard extends StatelessWidget {
  const GroupCard({
    super.key,
    required this.name,
    required this.description,
    required this.memberCount,
    required this.onTap,
    this.badge,
    this.badgeHighlighted = false,
    this.count,
  });

  final String name;

  final String description;

  final int memberCount;

  final VoidCallback onTap;

  final String? badge;

  /// true면 [badge]를 primary 색으로 (참여 중), false면 회색 (신청 중).
  final bool badgeHighlighted;

  /// 썸네일 왼쪽 위 빨간 숫자 배지. null이나 0이면 숨긴다.
  final int? count;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final text = Theme.of(context).textTheme;

    final title = text.titleMedium!.copyWith(fontWeight: FontWeight.w700);

    // 두 줄 사이를 본문(1.5)보다 좁게 (1.0이면 한글 받침이 다음 줄에 닿는다).
    final body = text.bodyMedium!.copyWith(
      color: scheme.onSurfaceVariant,
      height: 1.3,
    );

    final meta = text.labelMedium!.copyWith(color: scheme.onSurfaceVariant);

    final scaler = MediaQuery.textScalerOf(context);

    double lineOf(TextStyle s) => scaler.scale(s.fontSize!) * (s.height ?? 1.2);

    // 글 묶음 높이 = 글이 가장 길 때(제목 1줄 + 소개 2줄 + 인원 줄).
    // 소개가 몇 줄이든 모든 카드의 높이와 그림 크기가 같다 (글자 크기를 키우면 같이 커진다).
    final minHeight =
        lineOf(title) +
        AppSpacing.xs +
        lineOf(body) * 2 +
        AppSpacing.xs +
        lineOf(meta);

    // 글자 상자 안의 빈 곳 (Pretendard: 한글 윗선이 상자 위끝보다 0.15em, 아랫선이
    // 아래끝보다 0.16em 안쪽). 글 묶음을 이만큼 늘려 위로 올리면 실제 글자선이 그림
    // 위끝·아래끝에 닿는다. 자음만 있는 글자(ㅌㅊ)나 영문 소문자는 원래 낮아서 조금 아래에 보인다.
    final topGap = scaler.scale(title.fontSize!) * 0.15;

    final bottomGap = scaler.scale(meta.fontSize!) * 0.16;

    // 글을 그림 안쪽 위아래로 띄우는 여백.
    const inset = 6.0;

    // 그림 = 글 묶음 + 위아래 여백.
    final thumbnail = minHeight + inset * 2;

    // 상자 없이 목록 한 줄로 둔다 (썸네일이 줄을 구분). 눌림 효과만 둥글게.
    // 카드 사이 간격은 목록의 separator가 정한다 (카드 자체엔 위아래 여백 없음).
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: SizedBox(
        height: thumbnail,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 배지 숫자만 읽히면 뜻을 모르니 "가입 신청 N건"으로 읽힌다.
            Semantics(
              label: (count ?? 0) > 0 ? "가입 신청 $count건" : null,
              excludeSemantics: true,
              child: Badge.count(
                count: count ?? 0,
                isLabelVisible: (count ?? 0) > 0,
                alignment: AlignmentDirectional.topStart,
                offset: const Offset(-6, -6),
                backgroundColor: AppColors.error,
                textStyle: const TextStyle(fontWeight: FontWeight.w700),
                child: GroupThumbnail(size: thumbnail),
              ),
            ),

            const SizedBox(width: AppSpacing.lg),

            // 글은 그림 안쪽 위아래 [inset]씩: 실제 글자선 기준으로 제목 윗선이 그림 위끝에서
            // [inset] 아래, 인원 줄 아랫선이 그림 아래끝에서 [inset] 위. 글 묶음을 글자 상자의
            // 빈 곳만큼 늘려 그만큼 올려 그린다.
            Expanded(
              child: OverflowBox(
                alignment: Alignment.topLeft,
                maxHeight: double.infinity,
                child: Transform.translate(
                  offset: Offset(0, inset - topGap),
                  child: SizedBox(
                    height: minHeight + topGap + bottomGap,
                    // 제목은 위, 인원 줄은 아래.
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              name,
                              style: title,
                              // 첫 줄 위 여백을 빼서 글자 윗선이 그림 위끝에 맞게.
                              textHeightBehavior: const TextHeightBehavior(
                                applyHeightToFirstAscent: false,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),

                            if (description.isNotEmpty) ...[
                              const SizedBox(height: AppSpacing.xs),

                              Text(
                                description,
                                style: body,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ],
                        ),

                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.xs),
                          child: Row(
                            children: [
                              // 마지막 줄 아래 여백을 빼서 글자 아랫선이 그림 아래끝에 맞게.
                              Text(
                                "멤버 $memberCount명",
                                style: meta,
                                textHeightBehavior: const TextHeightBehavior(
                                  applyHeightToLastDescent: false,
                                ),
                              ),

                              if (badge != null) ...[
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.sm,
                                  ),
                                  child: Container(
                                    width: 1,
                                    height: 10,
                                    color: scheme.outlineVariant,
                                  ),
                                ),

                                Text(
                                  badge!,
                                  style: meta.copyWith(
                                    color: badgeHighlighted
                                        ? scheme.primary
                                        : scheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
