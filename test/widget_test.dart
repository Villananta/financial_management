import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'package:finance_management/main.dart';
import 'package:finance_management/models.dart';
import 'package:finance_management/screens/login_screen.dart';
import 'package:finance_management/screens/quick_add_transaction_screen.dart';
import 'package:finance_management/utils/finance_ui.dart';
import 'package:finance_management/utils/formatters.dart';
import 'package:finance_management/widgets/summary_card.dart';
import 'package:finance_management/widgets/transaction_tile.dart';
import 'package:finance_management/widgets/wallet_card.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID', null);
  });

  group('Formatters & Amount Parsers', () {
    test('formats Rupiah and Indonesian date/month cleanly', () {
      expect(formatRupiah(0), 'Rp 0');
      expect(formatRupiah(150000), 'Rp 150.000');
      expect(formatRupiah(-25500), '-Rp 25.500');
      final date = DateTime(2026, 12, 4);
      expect(formatIndonesianDate(date), '4 Des 2026');
      expect(formatIndonesianMonthYear(date), 'Desember 2026');
    });

    test('parses positive and non-negative Indonesian amounts', () {
      expect(parsePositiveAmount('50000'), 50000);
      expect(parsePositiveAmount('50.000'), 50000);
      expect(parsePositiveAmount('12500,50'), 12500.5);
      expect(parsePositiveAmount('0'), isNull);
      expect(parsePositiveAmount('-100'), isNull);
      expect(parsePositiveAmount('abc'), isNull);

      expect(parseNonNegativeAmount(''), 0);
      expect(parseNonNegativeAmount('0'), 0);
      expect(parseNonNegativeAmount('-1'), isNull);
    });
  });

  group('Models & Serialization', () {
    test('TransactionItem toJson includes nullable fields for updates', () {
      final now = DateTime(2026, 12, 4);
      final transfer = TransactionItem(
        id: 'tx-1',
        userId: 'u-1',
        walletId: 'w-1',
        targetWalletId: 'w-2',
        categoryId: null,
        type: 'transfer',
        amount: 100000,
        note: 'Top up',
        transactionDate: now,
        createdAt: now,
        updatedAt: now,
      );

      final edited = transfer.copyWith(
        type: 'expense',
        clearTargetWalletId: true,
        clearNote: true,
      );

      final json = edited.toJson();
      expect(json['type'], 'expense');
      expect(json.containsKey('target_wallet_id'), isTrue);
      expect(json['target_wallet_id'], isNull);
      expect(json.containsKey('note'), isTrue);
      expect(json['note'], isNull);
    });

    test('WalletBalance and MonthlySummary parse Supabase payloads', () {
      final balance = WalletBalance.fromJson({
        'id': 'w-1',
        'user_id': 'u-1',
        'name': 'BCA',
        'type': 'bank',
        'initial_balance': 500000,
        'current_balance': 750000,
      });
      expect(balance.currentBalance, 750000);

      final summary = MonthlySummary.fromJson({
        'total_income': 2000000,
        'total_expense': 750000,
        'net_cashflow': 1250000,
      });
      expect(summary.totalIncome, 2000000);
      expect(summary.totalExpense, 750000);
      expect(summary.netCashflow, 1250000);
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

  group('Finance Widgets & QuickAdd Flow', () {
    testWidgets('renders WalletCard, SummaryCard, and TransactionTile', (
      WidgetTester tester,
    ) async {
      final now = DateTime(2026, 12, 4);
      final wallet = const WalletBalance(
        id: 'w-1',
        userId: 'u-1',
        name: 'Dompet Tunai',
        type: 'cash',
        initialBalance: 100000,
        currentBalance: 250000,
      );
      final tx = TransactionItem(
        id: 'tx-1',
        userId: 'u-1',
        walletId: 'w-1',
        targetWalletId: 'w-2',
        type: 'transfer',
        amount: 50000,
        note: 'Pindah dana',
        transactionDate: now,
        createdAt: now,
        updatedAt: now,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                WalletCard(wallet: wallet),
                const SummaryCard(
                  label: 'Pemasukan',
                  amount: 500000,
                  color: Colors.green,
                  icon: Icons.south_west_rounded,
                ),
                TransactionTile(
                  item: tx,
                  walletName: 'Tunai',
                  targetWalletName: 'Bank',
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Dompet Tunai'), findsOneWidget);
      expect(find.text('Rp 250.000'), findsOneWidget);
      expect(find.text('Rp 500.000'), findsOneWidget);
      expect(find.text('Tunai → Bank'), findsOneWidget);
    });

    testWidgets(
      'QuickAddTransactionScreen validates amount and switches to Transfer cleanly',
      (WidgetTester tester) async {
        final now = DateTime(2026, 12, 4);
        final wallets = [
          Wallet(
            id: 'w-1',
            userId: 'u-1',
            name: 'Tunai',
            type: 'cash',
            initialBalance: 100000,
            createdAt: now,
            updatedAt: now,
          ),
          Wallet(
            id: 'w-2',
            userId: 'u-1',
            name: 'BCA',
            type: 'bank',
            initialBalance: 500000,
            createdAt: now,
            updatedAt: now,
          ),
        ];
        final categories = [
          Category(
            id: 'c-1',
            userId: 'u-1',
            name: 'Makan',
            type: 'expense',
            icon: 'restaurant',
            createdAt: now,
          ),
          Category(
            id: 'c-2',
            userId: 'u-1',
            name: 'Gaji',
            type: 'income',
            icon: 'payments',
            createdAt: now,
          ),
        ];

        TransactionItem? submitted;

        await tester.pumpWidget(
          MaterialApp(
            home: QuickAddTransactionScreen(
              initialWallets: wallets,
              initialCategories: categories,
              onSubmit: (item, isEdit) async {
                submitted = item;
              },
            ),
          ),
        );

        await tester.tap(find.text('Simpan Transaksi'));
        await tester.pump();
        expect(find.text('Masukkan nominal lebih dari 0'), findsOneWidget);

        // Switch across Pemasukan and Transfer to verify dropdown state sync.
        await tester.tap(find.text('Pemasukan'));
        await tester.pump();
        await tester.tap(find.text('Transfer'));
        await tester.pump();

        expect(find.text('Dari Dompet'), findsOneWidget);
        expect(find.text('Ke Dompet'), findsOneWidget);

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Nominal'),
          '75000',
        );
        await tester.tap(find.text('Simpan Transaksi'));
        await tester.pumpAndSettle();

        expect(submitted, isNotNull);
        expect(submitted!.type, 'transfer');
        expect(submitted!.walletId, 'w-1');
        expect(submitted!.targetWalletId, 'w-2');
        expect(submitted!.amount, 75000);
      },
    );
  });
}
