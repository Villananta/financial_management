import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'package:finance_management/main.dart';
import 'package:finance_management/screens/login_screen.dart';
import 'package:finance_management/utils/formatters.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID', null);
  });

  group('Formatters', () {
    test('formats Rupiah amounts cleanly', () {
      expect(formatRupiah(0), 'Rp 0');
      expect(formatRupiah(150000), 'Rp 150.000');
      expect(formatRupiah(-25500), '-Rp 25.500');
    });

    test('formats Indonesian date', () {
      final date = DateTime(2026, 12, 4);
      expect(formatIndonesianDate(date), '4 Des 2026');
    });
  });

  group('Auth & Config UI', () {
    testWidgets('shows setup instructions when Supabase env is missing', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const FinanceApp(supabaseReady: false));

      expect(find.text('Konfigurasi Supabase Belum Diisi'), findsOneWidget);
      expect(
        find.text('flutter run --dart-define-from-file=env.json'),
        findsOneWidget,
      );
    });

    testWidgets('LoginScreen validates empty fields and submits valid input', (
      WidgetTester tester,
    ) async {
      String? submittedEmail;
      String? submittedPassword;

      await tester.pumpWidget(
        MaterialApp(
          home: LoginScreen(
            onSignIn: (email, password) async {
              submittedEmail = email;
              submittedPassword = password;
            },
          ),
        ),
      );

      await tester.tap(find.text('Masuk'));
      await tester.pump();

      expect(find.text('Email wajib diisi'), findsOneWidget);
      expect(find.text('Password wajib diisi'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email'),
        'user@example.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'secret123',
      );
      await tester.tap(find.text('Masuk'));
      await tester.pumpAndSettle();

      expect(submittedEmail, 'user@example.com');
      expect(submittedPassword, 'secret123');
    });
  });
}
