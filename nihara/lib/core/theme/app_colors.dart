import 'package:flutter/material.dart';

/// Nihara colour palette — derived from the white-label config.
/// These are the default Nihara brand colours.
class AppColors {
  AppColors._();

  // ── Primary Palette ────────────────────────────────────
  static const Color background = Color(0xFFFAFAFA);       // Soft White
  static const Color surface = Color(0xFFFFFFFF);           // Pure White
  static const Color textPrimary = Color(0xFF1E1E1E);       // Charcoal
  static const Color textSecondary = Color(0xFF6B6B6B);     // Muted Grey
  static const Color textTertiary = Color(0xFF9E9E9E);      // Cool Grey

  // ── Brand Accent ───────────────────────────────────────
  static const Color blushRose = Color(0xFFD4A5A5);         // Blush Rose
  static const Color blushRoseLight = Color(0xFFF2E4E4);    // Light Blush
  static const Color goldAccent = Color(0xFFC9A84C);        // Gold Accent
  static const Color goldAccentLight = Color(0xFFF5EFD8);   // Light Gold

  // ── Semantic ───────────────────────────────────────────
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFE53935);
  static const Color warning = Color(0xFFFFA726);
  static const Color info = Color(0xFF42A5F5);

  // ── Neutrals ───────────────────────────────────────────
  static const Color divider = Color(0xFFEEEEEE);
  static const Color disabled = Color(0xFFBDBDBD);
  static const Color shimmerBase = Color(0xFFE0E0E0);
  static const Color shimmerHighlight = Color(0xFFF5F5F5);
  static const Color overlay = Color(0x80000000);

  // ── Order Status ───────────────────────────────────────
  static const Color statusPending = Color(0xFFFFA726);
  static const Color statusConfirmed = Color(0xFF42A5F5);
  static const Color statusShipped = Color(0xFF7E57C2);
  static const Color statusOutForDelivery = Color(0xFF26C6DA);
  static const Color statusDelivered = Color(0xFF66BB6A);
  static const Color statusCancelled = Color(0xFFEF5350);

  // ── Stock ──────────────────────────────────────────────
  static const Color stockLow = Color(0xFFFFA726);
  static const Color stockOut = Color(0xFFEF5350);
}
