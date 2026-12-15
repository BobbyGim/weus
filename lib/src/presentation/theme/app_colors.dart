import "package:material_ui/material_ui.dart";

/// 브랜드 팔레트. primary는 검정(주 행동·선택 상태), secondary는 흰색(검정 위 글씨·면),
/// 나머지는 Apple 시스템 회색(systemGray~systemGray6) 단계. tertiary 민트는 드물게 쓰는
/// 두 번째 강조색(공동일정).
abstract final class AppColors {
  static const primary = Color(0xFF000000);

  static const primaryPressed = Color(0xFF333333);

  /// 검정 primary의 옅은 면 (아이콘 바탕, 고른 날 등). 카드(gray100) 위에서도 보이게 한 단계 진하게.
  static const primarySoft = gray200;

  static const secondary = Color(0xFFFFFFFF);

  /// Second accent, mint. Used sparingly (e.g. 공동일정 in the calendar).
  static const tertiary = Color(0xFF13B5A6);

  static const tertiarySoft = Color(0xFFDDF6F3);

  /// Apple label에 가까운 검정. 순검정(primary)과 글씨를 살짝 구분한다.
  static const ink = Color(0xFF1C1C1E);

  /// secondaryLabel 자리. Apple의 60% 회색은 흰 바탕 3.4:1이라 진하게 (흰 5.1:1, gray100 4.6:1).
  static const gray600 = Color(0xFF6C6C70);

  /// systemGray. 비활성 글씨·보조 아이콘.
  static const gray400 = Color(0xFF8E8E93);

  /// systemGray3. 구분선(separator)·테두리.
  static const gray300 = Color(0xFFC7C7CC);

  /// systemGray5.
  static const gray200 = Color(0xFFE5E5EA);

  static const gray150 = Color(0xFFEBEBF0);

  /// systemGray6. 카드·입력 칸 바탕.
  static const gray100 = Color(0xFFF2F2F7);

  static const gray50 = Color(0xFFF8F8FA);

  /// systemBackground.
  static const paper = Color(0xFFFFFFFF);

  /// iOS 고대비 systemRed. 기본 #FF3B30은 흰 바탕 3.6:1이라 오류 글씨에 못 쓴다 (이 값은 5.4:1).
  static const error = Color(0xFFD70015);

  /// systemGreen. 켜진 스위치 트랙.
  static const switchOn = Color(0xFF34C759);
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
