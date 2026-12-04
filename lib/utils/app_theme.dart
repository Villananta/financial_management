import 'package:material_ui/material_ui.dart';

class AppTheme {
  AppTheme._();

  static const Color _seedBlue = Color(0xFF1E40AF);
  static const Color _profitGreen = Color(0xFF059669);

  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _seedBlue,
      secondary: _profitGreen,
      brightness: Brightness.light,
    );

    return _buildTheme(colorScheme);
  }

  static ThemeData dark() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _seedBlue,
      secondary: _profitGreen,
      brightness: Brightness.dark,
    );

    return _buildTheme(colorScheme);
  }

  static ThemeData _buildTheme(ColorScheme colorScheme) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
