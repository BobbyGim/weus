import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";

/// 내 정보 한 칸: 소제목([label])과 값([value]). 소제목과 값은 같은 크기·같은 여백,
/// 색으로만 구분한다. [action]이 없으면 읽기 전용.
class MyInfoField extends StatelessWidget {
  const MyInfoField({
    super.key,
    required this.label,
    required this.value,
    this.action,
  });

  final String label;

  final String value;

  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(left: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: text.bodyLarge!.copyWith(color: scheme.onSurfaceVariant),
          ),

          // 수정 버튼(44)이 있든 없든 칸 높이를 같게 맞춘다.
          SizedBox(
            height: 44,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodyLarge!.copyWith(
                      color: const Color(0xFF000000),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                ?action,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
