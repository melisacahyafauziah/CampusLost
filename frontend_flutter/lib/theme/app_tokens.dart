import 'package:material_ui/material_ui.dart';

/// Amicro Design System tokens adapted for CampusLost (Light & Dark modes).
/// Strictly avoids violet/lavender; uses crisp monochrome ink with calibrated
/// semantic colors solely for report/appointment statuses.
class AppTokens {
  AppTokens._();

  // Radii
  static const double radiusCard = 24.0;
  static const double radiusStage = 20.0;
  static const double radiusControl = 14.0;
  static const double radiusPill = 999.0;

  // Motion budget (hard rule: every one-shot transition < 300ms)
  static const Duration durationFast = Duration(milliseconds: 160);
  static const Duration durationNormal = Duration(milliseconds: 220);
  static const Duration durationEnter = Duration(milliseconds: 250);
  static const Duration durationExit = Duration(milliseconds: 140);
  static const Curve curveEaseOutExpo = Cubic(0.16, 1.0, 0.3, 1.0);
  static const Curve curveExit = Cubic(0.25, 0.46, 0.45, 0.94);

  // Max layout width & responsive breakpoints
  static const double maxContentWidth = 1360.0;
  static const double breakpointTablet = 700.0;
  static const double breakpointDesktop = 1080.0;

  // Light Mode Palette (Amicro tokens)
  static const Color lightBg = Color(0xFFF8F9FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightStage = Color(0xFFF1F3F5);
  static const Color lightBorder = Color(0xFFE5E7EB);
  static const Color lightBorderHover = Color(0xFFD1D5DB);
  static const Color lightInk = Color(0xFF0A0A0A);
  static const Color lightMuted = Color(0xFF52525B);
  static const Color lightSubtle = Color(0xFF71717A);
  static const Color lightPillTrack = Color(0xFFECEEF1);
  static const Color lightPillActive = Color(0xFFFFFFFF);

  // Dark Mode Palette (Amicro tokens)
  static const Color darkBg = Color(0xFF121212);
  static const Color darkSurface = Color(0xFF161616);
  static const Color darkStage = Color(0xFF0D0D0D);
  static const Color darkBorder = Color(0x12FFFFFF); // white/[0.07]
  static const Color darkBorderHover = Color(0x2EFFFFFF); // white/[0.18]
  static const Color darkInk = Color(0xFFFFFFFF);
  static const Color darkMuted = Color(0xFFA3A3A3);
  static const Color darkSubtle = Color(0xFF737373);
  static const Color darkPillTrack = Color(0xFF181818);
  static const Color darkPillActive = Color(0xFF2A2A2A);
}

@immutable
class CampusColors extends ThemeExtension<CampusColors> {
  const CampusColors({
    required this.pageBg,
    required this.cardBg,
    required this.stageBg,
    required this.border,
    required this.borderHover,
    required this.ink,
    required this.muted,
    required this.subtle,
    required this.pillTrack,
    required this.pillActive,
    required this.isDark,
  });

  final Color pageBg;
  final Color cardBg;
  final Color stageBg;
  final Color border;
  final Color borderHover;
  final Color ink;
  final Color muted;
  final Color subtle;
  final Color pillTrack;
  final Color pillActive;
  final bool isDark;

  static const light = CampusColors(
    pageBg: AppTokens.lightBg,
    cardBg: AppTokens.lightSurface,
    stageBg: AppTokens.lightStage,
    border: AppTokens.lightBorder,
    borderHover: AppTokens.lightBorderHover,
    ink: AppTokens.lightInk,
    muted: AppTokens.lightMuted,
    subtle: AppTokens.lightSubtle,
    pillTrack: AppTokens.lightPillTrack,
    pillActive: AppTokens.lightPillActive,
    isDark: false,
  );

  static const dark = CampusColors(
    pageBg: AppTokens.darkBg,
    cardBg: AppTokens.darkSurface,
    stageBg: AppTokens.darkStage,
    border: AppTokens.darkBorder,
    borderHover: AppTokens.darkBorderHover,
    ink: AppTokens.darkInk,
    muted: AppTokens.darkMuted,
    subtle: AppTokens.darkSubtle,
    pillTrack: AppTokens.darkPillTrack,
    pillActive: AppTokens.darkPillActive,
    isDark: true,
  );

  List<BoxShadow> get cardShadow => isDark
      ? [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 24,
            offset: const Offset(0, 6),
          ),
        ]
      : [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.045),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ];

  @override
  CampusColors copyWith({
    Color? pageBg,
    Color? cardBg,
    Color? stageBg,
    Color? border,
    Color? borderHover,
    Color? ink,
    Color? muted,
    Color? subtle,
    Color? pillTrack,
    Color? pillActive,
    bool? isDark,
  }) {
    return CampusColors(
      pageBg: pageBg ?? this.pageBg,
      cardBg: cardBg ?? this.cardBg,
      stageBg: stageBg ?? this.stageBg,
      border: border ?? this.border,
      borderHover: borderHover ?? this.borderHover,
      ink: ink ?? this.ink,
      muted: muted ?? this.muted,
      subtle: subtle ?? this.subtle,
      pillTrack: pillTrack ?? this.pillTrack,
      pillActive: pillActive ?? this.pillActive,
      isDark: isDark ?? this.isDark,
    );
  }

  @override
  CampusColors lerp(ThemeExtension<CampusColors>? other, double t) {
    if (other is! CampusColors) return this;
    return CampusColors(
      pageBg: Color.lerp(pageBg, other.pageBg, t)!,
      cardBg: Color.lerp(cardBg, other.cardBg, t)!,
      stageBg: Color.lerp(stageBg, other.stageBg, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderHover: Color.lerp(borderHover, other.borderHover, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      subtle: Color.lerp(subtle, other.subtle, t)!,
      pillTrack: Color.lerp(pillTrack, other.pillTrack, t)!,
      pillActive: Color.lerp(pillActive, other.pillActive, t)!,
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}

extension CampusColorsContext on BuildContext {
  CampusColors get campus =>
      Theme.of(this).extension<CampusColors>() ?? CampusColors.light;
}
