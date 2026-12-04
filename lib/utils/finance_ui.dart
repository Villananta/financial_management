import 'package:material_ui/material_ui.dart';

/// Semantic colors matching the Bento × Brutal × Glass palette in light & dark modes.
class FinanceColors {
  FinanceColors._();

  static bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color slateInk(BuildContext context) =>
      _isDark(context) ? const Color(0xFFF8FAFC) : const Color(0xFF0F172A);

  static Color border(BuildContext context) =>
      _isDark(context) ? const Color(0xFF94A3B8) : const Color(0xFF0F172A);

  static Color shadow(BuildContext context) =>
      _isDark(context) ? const Color(0xFF020617) : const Color(0xFF0F172A);

  static Color muted(BuildContext context) =>
      _isDark(context) ? const Color(0xFFCBD5E1) : const Color(0xFF334155);

  static Color indigo(BuildContext context) =>
      _isDark(context) ? const Color(0xFF818CF8) : const Color(0xFF4F46E5);

  static Color income(BuildContext context) =>
      _isDark(context) ? const Color(0xFF34D399) : const Color(0xFF006C4A);

  static Color incomeContainer(BuildContext context) =>
      _isDark(context) ? const Color(0xFF064E3B) : const Color(0xFFD1FAE5);

  static Color onIncomeContainer(BuildContext context) =>
      _isDark(context) ? const Color(0xFFD1FAE5) : const Color(0xFF003825);

  static Color expense(BuildContext context) =>
      _isDark(context) ? const Color(0xFFF87171) : const Color(0xFF9B000D);

  static Color expenseContainer(BuildContext context) =>
      _isDark(context) ? const Color(0xFF7F1D1D) : const Color(0xFFFFE4E6);

  static Color onExpenseContainer(BuildContext context) =>
      _isDark(context) ? const Color(0xFFFFE4E6) : const Color(0xFF690005);

  static Color transfer(BuildContext context) =>
      _isDark(context) ? const Color(0xFF818CF8) : const Color(0xFF4F46E5);

  static Color transferContainer(BuildContext context) =>
      _isDark(context) ? const Color(0xFF312E81) : const Color(0xFFE0E7FF);

  static Color onTransferContainer(BuildContext context) =>
      _isDark(context) ? const Color(0xFFE0E7FF) : const Color(0xFF312E81);

  static Color txTypeColor(BuildContext context, String type) => switch (type) {
        'income' => income(context),
        'expense' => expense(context),
        'transfer' => transfer(context),
        _ => slateInk(context),
      };

  static Color txContainerColor(BuildContext context, String type) =>
      switch (type) {
        'income' => incomeContainer(context),
        'expense' => expenseContainer(context),
        'transfer' => transferContainer(context),
        _ => Theme.of(context).colorScheme.surfaceContainerHighest,
      };

  static Color txOnContainerColor(BuildContext context, String type) =>
      switch (type) {
        'income' => onIncomeContainer(context),
        'expense' => onExpenseContainer(context),
        'transfer' => onTransferContainer(context),
        _ => slateInk(context),
      };
}

String walletTypeLabel(String type) => switch (type) {
      'cash' => 'Uang Tunai',
      'bank' => 'Bank',
      'ewallet' => 'E-Wallet',
      _ => type,
    };

IconData walletTypeIcon(String type) => switch (type) {
      'cash' => Icons.payments_outlined,
      'bank' => Icons.account_balance_outlined,
      'ewallet' => Icons.smartphone_outlined,
      _ => Icons.account_balance_wallet_outlined,
    };

Color walletTypeBg(BuildContext context, String type) => switch (type) {
      'cash' => Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF1E293B)
          : const Color(0xFFF3F4F6),
      'bank' => FinanceColors.transferContainer(context),
      'ewallet' => FinanceColors.incomeContainer(context),
      _ => FinanceColors.transferContainer(context),
    };

Color walletTypeFg(BuildContext context, String type) => switch (type) {
      'cash' => FinanceColors.slateInk(context),
      'bank' => FinanceColors.onTransferContainer(context),
      'ewallet' => FinanceColors.onIncomeContainer(context),
      _ => FinanceColors.onTransferContainer(context),
    };

String txTypeLabel(String type) => switch (type) {
      'income' => 'Pemasukan',
      'expense' => 'Pengeluaran',
      'transfer' => 'Transfer',
      _ => type,
    };

IconData txTypeIcon(String type) => switch (type) {
      'income' => Icons.north_east_rounded,
      'expense' => Icons.south_east_rounded,
      'transfer' => Icons.swap_horiz_rounded,
      _ => Icons.receipt_long_outlined,
    };

const Map<String, IconData> kCategoryIcons = {
  'category': Icons.category_outlined,
  'restaurant': Icons.restaurant_outlined,
  'shopping_bag': Icons.shopping_bag_outlined,
  'directions_car': Icons.directions_car_outlined,
  'home': Icons.home_outlined,
  'bolt': Icons.bolt_outlined,
  'medical_services': Icons.medical_services_outlined,
  'school': Icons.school_outlined,
  'sports_esports': Icons.sports_esports_outlined,
  'flight': Icons.flight_outlined,
  'payments': Icons.payments_outlined,
  'work': Icons.work_outline,
  'trending_up': Icons.trending_up_rounded,
  'card_giftcard': Icons.card_giftcard_outlined,
  'savings': Icons.savings_outlined,
  'subscriptions': Icons.subscriptions_outlined,
};

IconData categoryIconData(String name) =>
    kCategoryIcons[name] ?? Icons.category_outlined;

/// TextStyle helper with tabular numbers for clean Rupiah column alignment.
TextStyle monoAmountStyle(
  BuildContext context, {
  double fontSize = 15,
  Color? color,
}) =>
    TextStyle(
      fontFamily: 'monospace',
      fontFamilyFallback: const ['Red Hat Mono', 'Roboto Mono', 'monospace'],
      fontSize: fontSize,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.2,
      fontFeatures: const [FontFeature.tabularFigures()],
      color: color ?? FinanceColors.slateInk(context),
    );

/// Parses numeric text accepting digits, `.`, or `,` decimal separators.
double? parsePositiveAmount(String raw) {
  final cleaned = raw.trim().replaceAll(' ', '');
  if (cleaned.isEmpty) return null;
  final normalized = RegExp(r'^\d{1,3}([.,]\d{3})+$').hasMatch(cleaned)
      ? cleaned.replaceAll(RegExp(r'[.,]'), '')
      : cleaned.replaceAll(',', '.');
  final value = double.tryParse(normalized);
  if (value == null || value <= 0) return null;
  return value;
}

/// Parses balance amount allowing 0 or positive values (used for initial_balance).
double? parseNonNegativeAmount(String raw) {
  final cleaned = raw.trim().replaceAll(' ', '');
  if (cleaned.isEmpty) return 0;
  final normalized = RegExp(r'^\d{1,3}([.,]\d{3})+$').hasMatch(cleaned)
      ? cleaned.replaceAll(RegExp(r'[.,]'), '')
      : cleaned.replaceAll(',', '.');
  final value = double.tryParse(normalized);
  if (value == null || value < 0) return null;
  return value;
}

/// Converts Supabase PostgREST / PostgreSQL errors into concise Indonesian user feedback.
String friendlySupabaseError(Object error) {
  final msg = error.toString();
  if (msg.contains('23503') || msg.contains('foreign key constraint')) {
    return 'Data masih dipakai pada transaksi dan tidak bisa dihapus.';
  }
  if (msg.contains('check_transfer_wallets')) {
    return 'Dompet tujuan transfer wajib diisi dan berbeda dari dompet asal.';
  }
  return 'Terjadi kesalahan. Periksa koneksi dan coba lagi.';
}
