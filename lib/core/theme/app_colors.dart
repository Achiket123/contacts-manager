import 'package:flutter/material.dart';

/// Strict brutalist black-theme color palette.
///
/// No gradients, no transparency overlays for elevation, solid colors only.
abstract final class AppColors {
  // Backgrounds & surfaces
  static const Color background = Color(0xFF000000);
  static const Color surface = Color(0xFF111111);
  static const Color surfaceElevated = Color(0xFF1A1A1A);

  // Borders
  static const Color border = Color(0xFF2E2E2E);
  static const Color borderStrong = Color(0xFF4A4A4A);

  // Typography
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB3B3B3);
  static const Color textMuted = Color(0xFF737373);

  // Primary solid accent (Cyan)
  static const Color accent = Color(0xFF00E5FF);
  static const Color onAccent = Color(0xFF000000);

  // Semantic & sync status colors (solid)
  static const Color synced = Color(0xFF00E676);
  static const Color pending = Color(0xFFFFB300);
  static const Color failed = Color(0xFFFF3D3D);
  static const Color onFailed = Color(0xFFFFFFFF);
}
