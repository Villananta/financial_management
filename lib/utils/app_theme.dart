import 'package:material_ui/material_ui.dart';

class AppTheme {
  AppTheme._();

  static const Color ink = Color(0xFF000000);
  static const Color inkMuted = Color(0xFF1E293B);
  static const Color canvasBase = Color(0xFFEFF6FF);
  static const Color brutalYellow = Color(0xFFFFE600);
  static const Color brutalMint = Color(0xFFA7F3D0);
  static const Color brutalCoral = Color(0xFFFECDD3);
  static const Color brutalSky = Color(0xFFBAE6FD);
  static const Color income = Color(0xFF006C4A);
  static const Color expense = Color(0xFF9B000D);
  static const Color transfer = Color(0xFF1D4ED8);

  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: transfer,
      primary: transfer,
      onPrimary: Colors.white,
      primaryContainer: brutalSky,
      onPrimaryContainer: ink,
      secondary: income,
      onSecondary: Colors.white,
      secondaryContainer: brutalMint,
      onSecondaryContainer: ink,
      error: expense,
      onError: Colors.white,
      errorContainer: brutalCoral,
      onErrorContainer: ink,
      surface: canvasBase,
      onSurface: ink,
      onSurfaceVariant: inkMuted,
      outline: ink,
      brightness: Brightness.light,
    );

    return _buildTheme(colorScheme, isDark: false);
  }

  static ThemeData dark() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: transfer,
      primary: const Color(0xFF60A5FA),
      onPrimary: ink,
      primaryContainer: const Color(0xFF1E3A8A),
      onPrimaryContainer: brutalSky,
      secondary: const Color(0xFF34D399),
      onSecondary: ink,
      secondaryContainer: const Color(0xFF064E3B),
      onSecondaryContainer: brutalMint,
      error: const Color(0xFFF87171),
      onError: ink,
      errorContainer: const Color(0xFF7F1D1D),
      onErrorContainer: brutalCoral,
      surface: const Color(0xFF0B1120),
      onSurface: const Color(0xFFF8FAFC),
      onSurfaceVariant: const Color(0xFFCBD5E1),
      outline: const Color(0xFFCBD5E1),
      brightness: Brightness.dark,
    );

    return _buildTheme(colorScheme, isDark: true);
  }

  static ThemeData _buildTheme(ColorScheme colorScheme, {required bool isDark}) {
    final borderColor = isDark ? const Color(0xFFCBD5E1) : ink;
    final fillColor = isDark
        ? const Color(0xFF1E293B).withValues(alpha: 0.78)
        : Colors.white.withValues(alpha: 0.82);

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: fillColor,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.primary, width: 2.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.error, width: 2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.error, width: 2.5),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: borderColor.withValues(alpha: 0.4),
            width: 1.5,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: borderColor, width: 2),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          side: BorderSide(color: borderColor, width: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: borderColor, width: 2),
        ),
      ),
    );
  }
}
