import "package:material_ui/material_ui.dart";

/// 브랜드 팔레트. primary는 검정(주 행동·선택 상태), secondary는 흰색(검정 위 글씨·면),
/// 나머지는 회색 단계. tertiary 민트는 드물게 쓰는 두 번째 강조색(공동일정).
abstract final class AppColors {
  static const primary = Color(0xFF000000);

  static const primaryPressed = Color(0xFF333333);

  /// 검정 primary의 옅은 면 (아이콘 바탕, 고른 날 등). 카드(gray100) 위에서도 보이게 한 단계 진하게.
  static const primarySoft = gray200;

  static const secondary = Color(0xFFFFFFFF);

  /// Second accent, mint. Used sparingly (e.g. 공동일정 in the calendar).
  static const tertiary = Color(0xFF13B5A6);

  static const tertiarySoft = Color(0xFFDDF6F3);

  static const ink = Color(0xFF191F28);

  static const gray600 = Color(0xFF5D6066);

  static const gray400 = Color(0xFF9A9CA1);

  static const gray300 = Color(0xFFC9CBD0);

  static const gray200 = Color(0xFFE6E7EA);

  static const gray150 = Color(0xFFEDEEF0);

  static const gray100 = Color(0xFFF2F3F5);

  static const gray50 = Color(0xFFF7F7F8);

  static const paper = Color(0xFFFCFCFD);

  static const error = Color(0xFFE5484D);
}

const appColorScheme = ColorScheme(
  brightness: .light,
  primary: AppColors.primary,
  onPrimary: Colors.white,
  primaryContainer: AppColors.primarySoft,
  onPrimaryContainer: AppColors.primary,
  secondary: AppColors.secondary,
  onSecondary: AppColors.primary,
  secondaryContainer: AppColors.gray150,
  onSecondaryContainer: AppColors.ink,
  tertiary: AppColors.tertiary,
  onTertiary: Colors.white,
  tertiaryContainer: AppColors.tertiarySoft,
  onTertiaryContainer: Color(0xFF0A5C54),
  error: AppColors.error,
  onError: Colors.white,
  errorContainer: Color(0xFFFFE5E5),
  onErrorContainer: Color(0xFF8A1C20),
  surface: AppColors.paper,
  onSurface: AppColors.ink,
  onSurfaceVariant: AppColors.gray600,
  surfaceContainerLowest: Colors.white,
  surfaceContainerLow: AppColors.gray50,
  surfaceContainer: AppColors.gray100,
  surfaceContainerHigh: AppColors.gray150,
  surfaceContainerHighest: AppColors.gray200,
  outline: AppColors.gray300,
  outlineVariant: AppColors.gray200,
  inverseSurface: AppColors.ink,
  onInverseSurface: AppColors.gray100,
  // 스낵바(ink 바탕) 버튼 글자색.
  inversePrimary: AppColors.secondary,
  // No M3 elevation tint: surfaces stay neutral gray.
  surfaceTint: Colors.transparent,
);
