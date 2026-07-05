import 'package:flutter/material.dart';

/// Consistent spacing tokens for Nihara.
/// "White space is a design element" — PRD §9.1
class AppSpacing {
  AppSpacing._();

  // ── Base Scale ─────────────────────────────────────────
  static const double xxs = 4.0;
  static const double xs = 8.0;
  static const double sm = 12.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
  static const double xxxl = 64.0;

  // ── Page Padding ───────────────────────────────────────
  static const double pagePaddingMobile = 20.0;
  static const double pagePaddingTablet = 32.0;
  static const double pagePaddingDesktop = 48.0;

  // ── Card / Component ───────────────────────────────────
  static const double cardPadding = 16.0;
  static const double cardRadius = 16.0;
  static const double cardElevation = 0.0;

  // ── Input Fields ───────────────────────────────────────
  static const double inputHeight = 56.0;
  static const double inputRadius = 12.0;
  static const double inputPaddingH = 16.0;

  // ── Button ─────────────────────────────────────────────
  static const double buttonHeight = 52.0;
  static const double buttonRadius = 14.0;
  static const double buttonPaddingH = 24.0;

  // ── Bottom Navigation ──────────────────────────────────
  static const double bottomNavHeight = 72.0;

  // ── Sidebar (Desktop) ─────────────────────────────────
  static const double sidebarWidth = 220.0;

  // ── Grid ───────────────────────────────────────────────
  static const double gridSpacing = 16.0;
  static const int gridColumnsMobile = 2;
  static const int gridColumnsTablet = 3;
  static const int gridColumnsDesktop = 4;

  // ── Touch Targets (Accessibility) ──────────────────────
  static const double minTouchTarget = 48.0;

  // ── Animation Durations ────────────────────────────────
  static const Duration animFast = Duration(milliseconds: 200);
  static const Duration animMedium = Duration(milliseconds: 350);
  static const Duration animSlow = Duration(milliseconds: 500);

  // ── Convenience EdgeInsets ─────────────────────────────
  static const EdgeInsets paddingAllSm = EdgeInsets.all(sm);
  static const EdgeInsets paddingAllMd = EdgeInsets.all(md);
  static const EdgeInsets paddingAllLg = EdgeInsets.all(lg);
  static const EdgeInsets paddingHMd = EdgeInsets.symmetric(horizontal: md);
  static const EdgeInsets paddingHLg = EdgeInsets.symmetric(horizontal: lg);
}
