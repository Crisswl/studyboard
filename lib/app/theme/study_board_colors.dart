import 'package:material_ui/material_ui.dart';

/// StudyBoard design tokens. Dark is the reference theme; light keeps the same
/// hierarchy and accents with inverted surfaces.
@immutable
class StudyBoardColors extends ThemeExtension<StudyBoardColors> {
  const StudyBoardColors({
    required this.bg,
    required this.canvas,
    required this.surface,
    required this.surfaceStrong,
    required this.outline,
    required this.primary,
    required this.primaryBright,
    required this.onPrimary,
    required this.accent,
    required this.onAccent,
    required this.accentBorder,
    required this.secondary,
    required this.text,
    required this.textMuted,
    required this.danger,
    required this.dangerSurface,
    required this.dangerBorder,
    required this.success,
    required this.warning,
    required this.heroStart,
    required this.heroEnd,
    required this.heroBorder,
    required this.navStart,
    required this.navEnd,
    required this.blueBannerStart,
    required this.blueBannerEnd,
    required this.violetBannerStart,
    required this.violetBannerEnd,
    required this.iconTile,
    required this.inputFill,
    required this.scrim,
  });

  /// Sidebar, cards, and dark chips (white in light mode).
  final Color bg;

  /// Workspace and right rail background.
  final Color canvas;

  /// Blue-tinted surface for heroes and active navigation.
  final Color surface;
  final Color surfaceStrong;

  final Color outline;
  final Color primary;
  final Color primaryBright;
  final Color onPrimary;

  /// Lavender global CTA.
  final Color accent;
  final Color onAccent;
  final Color accentBorder;

  final Color secondary;
  final Color text;
  final Color textMuted;

  final Color danger;
  final Color dangerSurface;
  final Color dangerBorder;
  final Color success;
  final Color warning;

  final Color heroStart;
  final Color heroEnd;
  final Color heroBorder;
  final Color navStart;
  final Color navEnd;
  final Color blueBannerStart;
  final Color blueBannerEnd;
  final Color violetBannerStart;
  final Color violetBannerEnd;

  /// Background of small icon tiles.
  final Color iconTile;

  /// Filled input background inside dialogs.
  final Color inputFill;

  /// Modal barrier color.
  final Color scrim;

  static const dark = StudyBoardColors(
    bg: Color(0xFF030617),
    canvas: Color(0xFF20283B),
    surface: Color(0xFF1A2551),
    surfaceStrong: Color(0xFF243363),
    outline: Color(0xFF2C3850),
    primary: Color(0xFF3662E3),
    primaryBright: Color(0xFF5481E6),
    onPrimary: Color(0xFFFFFFFF),
    accent: Color(0xFFCCBDFA),
    onAccent: Color(0xFF17122B),
    accentBorder: Color(0xFFE1D7FF),
    secondary: Color(0xFF6658DB),
    text: Color(0xFFF5F7FC),
    textMuted: Color(0xFF97A3B7),
    danger: Color(0xFFE77975),
    dangerSurface: Color(0xFF292C3E),
    dangerBorder: Color(0xFF6A4651),
    success: Color(0xFF4CC38A),
    warning: Color(0xFFE2A84B),
    heroStart: Color(0xFF1A2654),
    heroEnd: Color(0xFF1B2550),
    heroBorder: Color(0xFF3E5FDB),
    navStart: Color(0xFF1A2551),
    navEnd: Color(0xFF152046),
    blueBannerStart: Color(0xFF325AD3),
    blueBannerEnd: Color(0xFF3459C5),
    violetBannerStart: Color(0xFF594BCF),
    violetBannerEnd: Color(0xFF6658DB),
    iconTile: Color(0xFF1B2A55),
    inputFill: Color(0xFF0C1224),
    scrim: Color(0xCC02040D),
  );

  static const light = StudyBoardColors(
    bg: Color(0xFFFFFFFF),
    canvas: Color(0xFFF1F4FA),
    surface: Color(0xFFE7EDFF),
    surfaceStrong: Color(0xFFDCE5FF),
    outline: Color(0xFFDCE3EF),
    primary: Color(0xFF2F5BDB),
    primaryBright: Color(0xFF4B77F0),
    onPrimary: Color(0xFFFFFFFF),
    accent: Color(0xFFCCBDFA),
    onAccent: Color(0xFF17122B),
    accentBorder: Color(0xFFB9A7F5),
    secondary: Color(0xFF6658DB),
    text: Color(0xFF111827),
    textMuted: Color(0xFF5C687A),
    danger: Color(0xFFB42318),
    dangerSurface: Color(0xFFFFF1F0),
    dangerBorder: Color(0xFFF1B7B3),
    success: Color(0xFF1A7F5A),
    warning: Color(0xFF9A5B0B),
    heroStart: Color(0xFFEAF0FF),
    heroEnd: Color(0xFFDDE7FF),
    heroBorder: Color(0xFFB8C8FF),
    navStart: Color(0xFFE7EDFF),
    navEnd: Color(0xFFDDE7FF),
    blueBannerStart: Color(0xFF325AD3),
    blueBannerEnd: Color(0xFF3459C5),
    violetBannerStart: Color(0xFF594BCF),
    violetBannerEnd: Color(0xFF6658DB),
    iconTile: Color(0xFFDDE7FF),
    inputFill: Color(0xFFF1F4FA),
    scrim: Color(0x66020617),
  );

  @override
  StudyBoardColors copyWith({
    Color? bg,
    Color? canvas,
    Color? surface,
    Color? surfaceStrong,
    Color? outline,
    Color? primary,
    Color? primaryBright,
    Color? onPrimary,
    Color? accent,
    Color? onAccent,
    Color? accentBorder,
    Color? secondary,
    Color? text,
    Color? textMuted,
    Color? danger,
    Color? dangerSurface,
    Color? dangerBorder,
    Color? success,
    Color? warning,
    Color? heroStart,
    Color? heroEnd,
    Color? heroBorder,
    Color? navStart,
    Color? navEnd,
    Color? blueBannerStart,
    Color? blueBannerEnd,
    Color? violetBannerStart,
    Color? violetBannerEnd,
    Color? iconTile,
    Color? inputFill,
    Color? scrim,
  }) {
    return StudyBoardColors(
      bg: bg ?? this.bg,
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceStrong: surfaceStrong ?? this.surfaceStrong,
      outline: outline ?? this.outline,
      primary: primary ?? this.primary,
      primaryBright: primaryBright ?? this.primaryBright,
      onPrimary: onPrimary ?? this.onPrimary,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      accentBorder: accentBorder ?? this.accentBorder,
      secondary: secondary ?? this.secondary,
      text: text ?? this.text,
      textMuted: textMuted ?? this.textMuted,
      danger: danger ?? this.danger,
      dangerSurface: dangerSurface ?? this.dangerSurface,
      dangerBorder: dangerBorder ?? this.dangerBorder,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      heroStart: heroStart ?? this.heroStart,
      heroEnd: heroEnd ?? this.heroEnd,
      heroBorder: heroBorder ?? this.heroBorder,
      navStart: navStart ?? this.navStart,
      navEnd: navEnd ?? this.navEnd,
      blueBannerStart: blueBannerStart ?? this.blueBannerStart,
      blueBannerEnd: blueBannerEnd ?? this.blueBannerEnd,
      violetBannerStart: violetBannerStart ?? this.violetBannerStart,
      violetBannerEnd: violetBannerEnd ?? this.violetBannerEnd,
      iconTile: iconTile ?? this.iconTile,
      inputFill: inputFill ?? this.inputFill,
      scrim: scrim ?? this.scrim,
    );
  }

  @override
  StudyBoardColors lerp(ThemeExtension<StudyBoardColors>? other, double t) {
    if (other is! StudyBoardColors) return this;
    return StudyBoardColors(
      bg: Color.lerp(bg, other.bg, t)!,
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceStrong: Color.lerp(surfaceStrong, other.surfaceStrong, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryBright: Color.lerp(primaryBright, other.primaryBright, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      accentBorder: Color.lerp(accentBorder, other.accentBorder, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      text: Color.lerp(text, other.text, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerSurface: Color.lerp(dangerSurface, other.dangerSurface, t)!,
      dangerBorder: Color.lerp(dangerBorder, other.dangerBorder, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      heroStart: Color.lerp(heroStart, other.heroStart, t)!,
      heroEnd: Color.lerp(heroEnd, other.heroEnd, t)!,
      heroBorder: Color.lerp(heroBorder, other.heroBorder, t)!,
      navStart: Color.lerp(navStart, other.navStart, t)!,
      navEnd: Color.lerp(navEnd, other.navEnd, t)!,
      blueBannerStart: Color.lerp(blueBannerStart, other.blueBannerStart, t)!,
      blueBannerEnd: Color.lerp(blueBannerEnd, other.blueBannerEnd, t)!,
      violetBannerStart: Color.lerp(
        violetBannerStart,
        other.violetBannerStart,
        t,
      )!,
      violetBannerEnd: Color.lerp(violetBannerEnd, other.violetBannerEnd, t)!,
      iconTile: Color.lerp(iconTile, other.iconTile, t)!,
      inputFill: Color.lerp(inputFill, other.inputFill, t)!,
      scrim: Color.lerp(scrim, other.scrim, t)!,
    );
  }
}
