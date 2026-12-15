import "package:cupertino_ui/cupertino_ui.dart"
    show CupertinoPageTransitionsBuilder;
import "package:material_ui/material_ui.dart";

import "app_colors.dart";
import "app_tokens.dart";

const _scheme = appColorScheme;

/// 앱 전체 고정폭 숫자: 날짜·시간·개수의 자릿수가 위아래로 맞는다.
const _tabularFigures = [FontFeature.tabularFigures()];

/// Apple Dynamic Type(Large, 기본) 크기를 Pretendard로 옮긴 단계. 한글은 Apple 행간(1.29)이
/// 빽빽해서 본문 행간만 넓힌다. 괄호는 대응하는 Apple 스타일. 색은 color scheme에서 온다.
const _textTheme = TextTheme(
  // Large Title 34
  displayLarge: TextStyle(
    fontFeatures: _tabularFigures,
    fontSize: 34,
    fontWeight: .w700,
    height: 1.2,
    letterSpacing: -0.8,
  ),
  // Title 1 28
  displayMedium: TextStyle(
    fontFeatures: _tabularFigures,
    fontSize: 28,
    fontWeight: .w700,
    height: 1.22,
    letterSpacing: -0.6,
  ),
  // Title 1 28 (Regular 대신 굵게: 한 화면 큰 제목)
  displaySmall: TextStyle(
    fontFeatures: _tabularFigures,
    fontSize: 28,
    fontWeight: .w700,
    height: 1.22,
    letterSpacing: -0.6,
  ),
  // Title 2 22
  headlineLarge: TextStyle(
    fontFeatures: _tabularFigures,
    fontSize: 22,
    fontWeight: .w700,
    height: 1.3,
    letterSpacing: -0.4,
  ),
  // Title 2 22
  headlineMedium: TextStyle(
    fontFeatures: _tabularFigures,
    fontSize: 22,
    fontWeight: .w600,
    height: 1.3,
    letterSpacing: -0.4,
  ),
  // Title 3 20
  headlineSmall: TextStyle(
    fontFeatures: _tabularFigures,
    fontSize: 20,
    fontWeight: .w700,
    height: 1.3,
    letterSpacing: -0.3,
  ),
  // Headline 17 (내비게이션 바 제목)
  titleLarge: TextStyle(
    fontFeatures: _tabularFigures,
    fontSize: 17,
    fontWeight: .w600,
    height: 1.35,
    letterSpacing: -0.3,
  ),
  // Callout 16 강조
  titleMedium: TextStyle(
    fontFeatures: _tabularFigures,
    fontSize: 16,
    fontWeight: .w600,
    height: 1.4,
    letterSpacing: -0.2,
  ),
  // Subhead 15 강조
  titleSmall: TextStyle(
    fontFeatures: _tabularFigures,
    fontSize: 15,
    fontWeight: .w600,
    height: 1.4,
    letterSpacing: -0.15,
  ),
  // Body 17
  bodyLarge: TextStyle(
    fontFeatures: _tabularFigures,
    fontSize: 17,
    fontWeight: .w400,
    height: 1.5,
    letterSpacing: -0.3,
  ),
  // Subhead 15
  bodyMedium: TextStyle(
    fontFeatures: _tabularFigures,
    fontSize: 15,
    fontWeight: .w400,
    height: 1.5,
    letterSpacing: -0.15,
  ),
  // Footnote 13
  bodySmall: TextStyle(
    fontFeatures: _tabularFigures,
    fontSize: 13,
    fontWeight: .w400,
    height: 1.45,
    letterSpacing: -0.05,
  ),
  // Headline 17: Apple 버튼 글씨
  labelLarge: TextStyle(
    fontFeatures: _tabularFigures,
    fontSize: 17,
    fontWeight: .w600,
    height: 1.3,
    letterSpacing: -0.3,
  ),
  labelMedium: TextStyle(
    fontFeatures: _tabularFigures,
    fontSize: 13,
    fontWeight: .w500,
    height: 1.3,
    letterSpacing: 0,
  ),
  labelSmall: TextStyle(
    fontFeatures: _tabularFigures,
    fontSize: 12,
    fontWeight: .w500,
    height: 1.3,
    letterSpacing: 0,
  ),
);

// iOS 26의 큰 버튼처럼 캡슐 모양.
const _buttonShape = StadiumBorder();

// Apple 큰 버튼 높이 50.
const _buttonSize = Size(64, 50);

const _buttonPadding = EdgeInsets.symmetric(horizontal: AppSpacing.xl);

final _inputBorder = OutlineInputBorder(
  borderRadius: .circular(AppRadius.md),
  borderSide: .none,
);

// A getter, not a `final`: a top-level final is built once, so hot reload
// would keep showing the old theme until a full restart.
ThemeData get appTheme => ThemeData(
  fontFamily: "Pretendard",
  colorScheme: _scheme,
  // iOS엔 물결(ripple)이 없다. 누름 반응은 버튼 상태 색·highlight로 남는다.
  splashFactory: NoSplash.splashFactory,
  textTheme: _textTheme,
  scaffoldBackgroundColor: _scheme.surface,

  // Android slides pages in from the side too, like iOS.
  pageTransitionsTheme: const PageTransitionsTheme(
    builders: {
      TargetPlatform.android: CupertinoPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    },
  ),

  appBarTheme: AppBarTheme(
    backgroundColor: _scheme.surface,
    foregroundColor: _scheme.onSurface,
    elevation: 0,
    scrolledUnderElevation: 0,
    // iOS 내비게이션 바처럼 제목 가운데.
    centerTitle: true,
    titleTextStyle: _textTheme.titleLarge?.copyWith(
      color: _scheme.onSurface,
      fontFamily: "Pretendard",
    ),
    // 헤더 버튼을 그룹 홈 위 버튼(GroupHeroButton)과 같게: 24 아이콘(Material·Lucide
    // 표준), 버튼 가운데가 가장자리에서 40 (16 여백 + 48 터치 영역의 절반).
    // 왼쪽은 80 칸 가운데, 오른쪽은 16 여백.
    leadingWidth: 80,
    actionsPadding: const EdgeInsets.only(right: AppSpacing.lg),
    iconTheme: IconThemeData(color: _scheme.onSurface, size: 24),
    actionsIconTheme: IconThemeData(color: _scheme.onSurface, size: 24),
  ),

  // 검정 primary = 화면의 주 행동 하나.
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: _buttonSize,
      padding: _buttonPadding,
      shape: _buttonShape,
      textStyle: _textTheme.labelLarge,
      disabledBackgroundColor: _scheme.surfaceContainerHigh,
      disabledForegroundColor: AppColors.gray400,
    ),
  ),

  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      minimumSize: _buttonSize,
      padding: _buttonPadding,
      shape: _buttonShape,
      textStyle: _textTheme.labelLarge,
      foregroundColor: _scheme.onSurface,
      side: BorderSide(color: _scheme.outline),
    ),
  ),

  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      shape: _buttonShape,
      textStyle: _textTheme.labelLarge,
    ),
  ),

  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    // iOS 입력칸처럼 테두리 없이 회색 면(systemGray6)으로 구분한다.
    fillColor: _scheme.surfaceContainer,
    contentPadding: const .symmetric(
      horizontal: AppSpacing.lg,
      vertical: AppSpacing.md + 2,
    ),
    hintStyle: _textTheme.bodyLarge?.copyWith(color: _scheme.onSurfaceVariant),
    border: _inputBorder,
    enabledBorder: _inputBorder,
    focusedBorder: _inputBorder.copyWith(
      borderSide: BorderSide(color: _scheme.primary, width: 1.5),
    ),
    errorBorder: _inputBorder.copyWith(
      borderSide: BorderSide(color: _scheme.error),
    ),
    focusedErrorBorder: _inputBorder.copyWith(
      borderSide: BorderSide(color: _scheme.error, width: 1.5),
    ),
  ),

  // 테두리 없이 옅은 회색 면으로만 구분한다 (흰 카드 + 회색 테두리는 쓰지 않음).
  cardTheme: CardThemeData(
    color: _scheme.surfaceContainer,
    elevation: 0,
    margin: .zero,
    shape: RoundedRectangleBorder(borderRadius: .circular(AppRadius.lg)),
  ),

  chipTheme: ChipThemeData(
    shape: const StadiumBorder(),
    side: .none,
    showCheckmark: false,
    backgroundColor: _scheme.surfaceContainer,
    selectedColor: _scheme.primary,
    // 고른 칩(검정 primary 배경)은 흰 secondary 글씨. FilterChip은 secondaryLabelStyle을
    // 안 써서 글자색을 상태로 정한다.
    labelStyle: _textTheme.labelMedium?.copyWith(
      color: WidgetStateColor.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? _scheme.secondary
            : _scheme.onSurface,
      ),
    ),
    secondaryLabelStyle: _textTheme.labelMedium?.copyWith(
      color: _scheme.secondary,
    ),
  ),

  // 하단 탭 바는 NavigationBar가 아니라 직접 그린 캡슐(AppTabBar)이라 테마가 없다.

  // iOS separator: 0.5 두께 머리카락 선.
  dividerTheme: DividerThemeData(
    color: _scheme.outline,
    thickness: 0.5,
    space: 0.5,
  ),

  // iOS 활동 표시기처럼 회색 스피너.
  progressIndicatorTheme: const ProgressIndicatorThemeData(
    color: AppColors.gray400,
  ),

  // iOS 토글: 켜면 초록 트랙, 흰 원, 테두리 없음.
  switchTheme: SwitchThemeData(
    thumbColor: const WidgetStatePropertyAll(Colors.white),
    trackColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? AppColors.switchOn
          : AppColors.gray200,
    ),
    trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
  ),

  snackBarTheme: SnackBarThemeData(
    behavior: .floating,
    backgroundColor: _scheme.inverseSurface,
    contentTextStyle: _textTheme.bodyMedium?.copyWith(
      color: _scheme.onInverseSurface,
    ),
    shape: RoundedRectangleBorder(borderRadius: .circular(AppRadius.md)),
  ),

  bottomSheetTheme: BottomSheetThemeData(
    backgroundColor: _scheme.surface,
    showDragHandle: true,
    dragHandleColor: _scheme.outline,
    shape: const RoundedRectangleBorder(
      borderRadius: .vertical(top: .circular(AppRadius.xl)),
    ),
  ),

  dialogTheme: DialogThemeData(
    backgroundColor: _scheme.surface,
    shape: RoundedRectangleBorder(borderRadius: .circular(AppRadius.xl)),
    titleTextStyle: _textTheme.titleLarge?.copyWith(color: _scheme.onSurface),
    contentTextStyle: _textTheme.bodyMedium?.copyWith(
      color: _scheme.onSurfaceVariant,
    ),
  ),
);
