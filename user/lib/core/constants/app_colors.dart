import 'package:flutter/material.dart';

/// Design tokens sourced from ui-ux-pro-max (Terracotta + Fresh Emerald + Warm Cream).
class AppColors {
  AppColors._();

  // Primary palette (Warm Terracotta)
  static const Color primary = Color(0xFF9A3412);
  static const Color primaryLight = Color(0xFFFFF1EB);
  static const Color primaryDark = Color(0xFF7C2D12);

  // Secondary & Accent (Burnt Orange + Fresh Emerald)
  static const Color secondary = Color(0xFFC2410C);
  static const Color accent = Color(0xFF059669);
  static const Color accentLight = Color(0xFFECFDF5);

  // Status colors
  static const Color success = Color(0xFF059669);
  static const Color warning = Color(0xFFD97706);
  static const Color error = Color(0xFFDC2626);
  static const Color info = Color(0xFF2563EB);

  // Neutral colors (Warm Cream Canvas & High-Contrast Ink)
  static const Color background = Color(0xFFFFFBEB);
  static const Color surface = Colors.white;
  static const Color muted = Color(0xFFF8F2F0);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color border = Color(0xFFF2E6E2);
  static const Color divider = Color(0xFFF2E6E2);
}
