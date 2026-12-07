import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness b) {
    final isDark = b == Brightness.dark;
    final bg = isDark ? AppColors.darkBg : AppColors.lightBg;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final onSurface = isDark ? Colors.white : const Color(0xFF111827);

    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: b,
        ).copyWith(
          primary: AppColors.primary,
          secondary: AppColors.secondary,
          tertiary: AppColors.accent,
          surface: surface,
          onSurface: onSurface,
        );

    return ThemeData(
      useMaterial3: true,
      brightness: b,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      canvasColor: bg,
      splashFactory: InkRipple.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: onSurface,
        centerTitle: true,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      extensions: <ThemeExtension<dynamic>>[
        EventlyColors(
          surface: surface,
          surfaceHigh: isDark
              ? AppColors.darkSurfaceHigh
              : AppColors.lightSurfaceHigh,
          border: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          muted: isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280),
          shadow: isDark
              ? Colors.black.withValues(alpha: 0.35)
              : const Color(0xFF1E293B).withValues(alpha: 0.10),
        ),
      ],
    );
  }
}

/// Couleurs supplémentaires accessibles via `context.ev`.
class EventlyColors extends ThemeExtension<EventlyColors> {
  const EventlyColors({
    required this.surface,
    required this.surfaceHigh,
    required this.border,
    required this.muted,
    required this.shadow,
  });

  final Color surface;
  final Color surfaceHigh;
  final Color border;
  final Color muted;
  final Color shadow;

  @override
  EventlyColors copyWith({
    Color? surface,
    Color? surfaceHigh,
    Color? border,
    Color? muted,
    Color? shadow,
  }) => EventlyColors(
    surface: surface ?? this.surface,
    surfaceHigh: surfaceHigh ?? this.surfaceHigh,
    border: border ?? this.border,
    muted: muted ?? this.muted,
    shadow: shadow ?? this.shadow,
  );

  @override
  EventlyColors lerp(ThemeExtension<EventlyColors>? other, double t) {
    if (other is! EventlyColors) return this;
    return EventlyColors(
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceHigh: Color.lerp(surfaceHigh, other.surfaceHigh, t)!,
      border: Color.lerp(border, other.border, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
    );
  }
}

extension EventlyThemeX on BuildContext {
  EventlyColors get ev => Theme.of(this).extension<EventlyColors>()!;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  Color get onSurface => Theme.of(this).colorScheme.onSurface;
}
