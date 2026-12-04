import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

final NumberFormat _rupiahFormatter = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
);

final DateFormat _dateFormatter = DateFormat('d MMM yyyy', 'id_ID');
final DateFormat _monthYearFormatter = DateFormat('MMMM yyyy', 'id_ID');

String formatRupiah(num amount) {
  final formatted = _rupiahFormatter.format(amount.abs());
  return amount < 0 ? '-$formatted' : formatted;
}

String formatIndonesianDate(DateTime date) => _dateFormatter.format(date);

String formatIndonesianMonthYear(DateTime date) =>
    _monthYearFormatter.format(date);

void showAppSnackBar(
  BuildContext context,
  String message, {
  bool isError = false,
}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
      behavior: SnackBarBehavior.floating,
    ),
  );
}
