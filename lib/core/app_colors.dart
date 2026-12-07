import 'package:flutter/material.dart';

/// Palette Evently (rouge / orange / jaune) + surfaces clair & sombre.
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFFE11D48);
  static const Color secondary = Color(0xFFF97316);
  static const Color accent = Color(0xFFFACC15);
  static const Color success = Color(0xFF22C55E);
  static const Color info = Color(0xFF3B82F6);

  // Sombre
  static const Color darkBg = Color(0xFF111827);
  static const Color darkSurface = Color(0xFF1B2333);
  static const Color darkSurfaceHigh = Color(0xFF243044);
  static const Color darkBorder = Color(0xFF2B3750);

  // Clair
  static const Color lightBg = Color(0xFFF8F9FD);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceHigh = Color(0xFFF1F3F9);
  static const Color lightBorder = Color(0xFFE5E8F0);

  static const LinearGradient brand = LinearGradient(
    colors: [primary, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient brandWarm = LinearGradient(
    colors: [primary, secondary, accent],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
