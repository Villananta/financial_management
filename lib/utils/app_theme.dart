import 'package:material_ui/material_ui.dart';

class AppTheme {
  AppTheme._();

  static const Color bentoBg = Color(0xFFF3F4F6);
  static const Color bentoSlate = Color(0xFF0F172A);
  static const Color bentoMuted = Color(0xFF334155);
  static const Color bentoIndigo = Color(0xFF4F46E5);
  static const Color bentoIndigoSoft = Color(0xFFE0E7FF);
  static const Color bentoOnIndigoSoft = Color(0xFF312E81);

  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: bentoIndigo,
      primary: bentoIndigo,
      onPrimary: Colors.white,
      primaryContainer: bentoIndigoSoft,
      onPrimaryContainer: bentoOnIndigoSoft,
      secondary: const Color(0xFF006C4A),
      onSecondary: Colors.white,
      secondaryContainer: const Color(0xFFD1FAE5),
      onSecondaryContainer: const Color(0xFF003825),
      error: const Color(0xFF9B000D),
      onError: Colors.white,
      errorContainer: const Color(0xFFFFE4E6),
      onErrorContainer: const Color(0xFF690005),
      surface: bentoBg,
      onSurface: bentoSlate,
      onSurfaceVariant: bentoMuted,
      outline: bentoSlate,
      brightness: Brightness.light,
    );

    return _buildTheme(colorScheme, isDark: false);
  }

  static ThemeData dark() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: bentoIndigo,
      primary: const Color(0xFF818CF8),
      onPrimary: bentoSlate,
      primaryContainer: const Color(0xFF312E81),
      onPrimaryContainer: bentoIndigoSoft,
      secondary: const Color(0xFF34D399),
      onSecondary: bentoSlate,
      secondaryContainer: const Color(0xFF064E3B),
      onSecondaryContainer: const Color(0xFFD1FAE5),
      error: const Color(0xFFF87171),
      onError: bentoSlate,
      errorContainer: const Color(0xFF7F1D1D),
      onErrorContainer: const Color(0xFFFFE4E6),
      surface: const Color(0xFF0B1120),
      onSurface: const Color(0xFFF8FAFC),
      onSurfaceVariant: const Color(0xFFCBD5E1),
      outline: const Color(0xFFCBD5E1),
      brightness: Brightness.dark,
    );

    return _buildTheme(colorScheme, isDark: true);
  }

  static ThemeData _buildTheme(ColorScheme colorScheme, {required bool isDark}) {
    final borderColor =
        isDark ? const Color(0xFFCBD5E1) : bentoSlate;
    final fillColor = isDark
        ? const Color(0xFF1E293B).withValues(alpha: 0.78)
        : Colors.white.withValues(alpha: 0.84);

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
