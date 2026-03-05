import 'package:flutter/material.dart';

/// Centralized theme-aware colors and gradients.
/// All screens should use [AppTheme.of(context)] instead of hardcoded colors.
class AppTheme {
  final bool isDark;

  AppTheme._(this.isDark);

  factory AppTheme.of(BuildContext context) {
    return AppTheme._(Theme.of(context).brightness == Brightness.dark);
  }

  // ── Background gradients ──
  List<Color> get bgGradient => isDark
      ? const [
          Color(0xFF0F0F23),
          Color(0xFF1A1A3E),
          Color(0xFF6C5CE7),
          Color(0xFF00CEC9),
        ]
      : const [
          Color(0xFFF0EEFF),
          Color(0xFFE8E4FF),
          Color(0xFFD4CFFF),
          Color(0xFFB8F0EE),
        ];

  List<Color> get favGradient => isDark
      ? const [
          Color(0xFF0F0F23),
          Color(0xFF1A1A3E),
          Color(0xFFFD79A8),
          Color(0xFFE17055),
        ]
      : const [
          Color(0xFFFFF0F5),
          Color(0xFFFFE4EC),
          Color(0xFFFFD1DC),
          Color(0xFFFFBECF),
        ];

  // ── Primary accent gradients ──
  List<Color> get accentGradient =>
      const [Color(0xFF6C5CE7), Color(0xFF00CEC9)];

  List<Color> get pinkGradient =>
      const [Color(0xFFFD79A8), Color(0xFFE17055)];

  // ── Text colors ──
  Color get textPrimary =>
      isDark ? Colors.white : const Color(0xFF2D3436);

  Color get textSecondary => isDark
      ? Colors.white.withOpacity(0.5)
      : const Color(0xFF636E72);

  Color get textMuted => isDark
      ? Colors.white.withOpacity(0.35)
      : const Color(0xFFB2BEC3);

  Color get textOnAccent => Colors.white;

  // ── Glass / card colors ──
  Color get glassColor => isDark
      ? Colors.white.withOpacity(0.08)
      : Colors.white.withOpacity(0.65);

  Color get glassBorder => isDark
      ? Colors.white.withOpacity(0.1)
      : Colors.black.withOpacity(0.06);

  Color get cardSurface => isDark
      ? Colors.white.withOpacity(0.06)
      : Colors.white.withOpacity(0.7);

  // ── Input fields ──
  Color get inputBg => isDark
      ? Colors.white.withOpacity(0.06)
      : Colors.white.withOpacity(0.6);

  Color get inputBorder => isDark
      ? Colors.white.withOpacity(0.08)
      : Colors.black.withOpacity(0.06);

  // ── Icons ──
  Color get iconPrimary => isDark
      ? Colors.white.withOpacity(0.7)
      : const Color(0xFF2D3436).withOpacity(0.7);

  Color get iconMuted => isDark
      ? Colors.white.withOpacity(0.3)
      : const Color(0xFF636E72).withOpacity(0.5);

  // ── Particle colors ──
  Color get particle1 =>
      isDark ? const Color(0xFF6C5CE7) : const Color(0xFFD4CFFF);

  Color get particle2 =>
      isDark ? const Color(0xFF00CEC9) : const Color(0xFFB8F0EE);

  Color get favParticle1 =>
      isDark ? const Color(0xFFFD79A8) : const Color(0xFFFFD1DC);

  Color get favParticle2 =>
      isDark ? const Color(0xFFE17055) : const Color(0xFFFFBECF);

  // ── Bottom nav ──
  Color get navBg =>
      isDark ? const Color(0xFF0F0F23) : Colors.white;

  Color get navBorder => isDark
      ? Colors.white.withOpacity(0.06)
      : Colors.black.withOpacity(0.05);

  Color get navInactive =>
      isDark ? Colors.grey.shade600 : Colors.grey.shade400;

  // ── Dropdown / dialog ──
  Color get dialogBg =>
      isDark ? const Color(0xFF1A1A3E) : Colors.white;

  Color get dropdownBg =>
      isDark ? const Color(0xFF1A1A3E) : Colors.white;

  // ── Overlays ──
  Color get overlayDark => isDark
      ? Colors.black.withOpacity(0.3)
      : Colors.black.withOpacity(0.15);

  // ── Category chip ──
  Color get chipBg => isDark
      ? Colors.white.withOpacity(0.06)
      : Colors.white.withOpacity(0.5);

  Color get chipBorder => isDark
      ? Colors.white.withOpacity(0.06)
      : Colors.black.withOpacity(0.04);

  // ── Blur intensity ──
  double get blurSigma => isDark ? 15.0 : 12.0;

  // ── Switch colors ──
  Color get switchActive => const Color(0xFF00CEC9);

  Color get switchActiveTrack => isDark
      ? const Color(0xFF00CEC9).withOpacity(0.3)
      : const Color(0xFF00CEC9).withOpacity(0.25);

  Color get switchInactiveThumb =>
      isDark ? Colors.grey.shade400 : Colors.grey.shade300;

  Color get switchInactiveTrack => isDark
      ? Colors.white.withOpacity(0.1)
      : Colors.grey.shade200;

  // ── Image placeholder bg ──
  Color get imagePlaceholderBg => isDark
      ? const Color(0xFF6C5CE7).withOpacity(0.15)
      : const Color(0xFF6C5CE7).withOpacity(0.08);

  Color get imagePlaceholderBg2 => isDark
      ? const Color(0xFF00CEC9).withOpacity(0.15)
      : const Color(0xFF00CEC9).withOpacity(0.08);

  // ── SliverAppBar bg ──
  Color get appBarBg => isDark
      ? const Color(0xFF0F0F23).withOpacity(0.8)
      : Colors.white.withOpacity(0.85);

  // ── Gradient overlay on images ──
  List<Color> get imageOverlayGradient => isDark
      ? [Colors.transparent, const Color(0xFF0F0F23).withOpacity(0.8)]
      : [Colors.transparent, Colors.white.withOpacity(0.85)];

  // ── Snackbar ──
  Color get snackSuccess => const Color(0xFF00B894);
}
