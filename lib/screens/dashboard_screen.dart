import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../services.dart';
import '../utils/finance_ui.dart';
import '../utils/formatters.dart';
import '../widgets/bento_surface.dart';
import '../widgets/summary_card.dart';
import '../widgets/transaction_tile.dart';
import '../widgets/wallet_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    this.refreshVersion = 0,
    required this.onQuickAdd,
    required this.onOpenHistory,
    required this.onOpenMasterData,
  });

  final int refreshVersion;
  final ValueChanged<String> onQuickAdd;
  final void Function({String? walletId, String? type}) onOpenHistory;
  final VoidCallback onOpenMasterData;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _walletService = WalletService();
  final _categoryService = CategoryService();
  final _txService = TransactionService();

  List<WalletBalance> _balances = const [];
  MonthlySummary _summary = const MonthlySummary(
    totalIncome: 0,
    totalExpense: 0,
    netCashflow: 0,
  );
  List<TransactionItem> _recentTransactions = const [];
  Map<String, String> _walletNames = const {};
  Map<String, Category> _categoryMap = const {};

  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  @override
  void didUpdateWidget(covariant DashboardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshVersion != widget.refreshVersion) {
      _loadDashboard();
    }
  }

  Future<void> _loadDashboard() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month, 1);
    final monthEnd = DateTime(now.year, now.month + 1, 0);

    try {
      final results = await Future.wait([
        _walletService.getBalances(),
        _txService.getMonthlySummary(now.year, now.month),
        _txService.getAll(startDate: monthStart, endDate: monthEnd),
        _categoryService.getAll(),
      ]);

      if (!mounted) return;
      final balances = results[0] as List<WalletBalance>;
      final summary = results[1] as MonthlySummary;
      final txs = results[2] as List<TransactionItem>;
      final categories = results[3] as List<Category>;

      setState(() {
        _balances = balances;
        _summary = summary;
        _recentTransactions = txs.take(4).toList();
        _walletNames = {for (final w in balances) w.id: w.name};
        _categoryMap = {for (final c in categories) c.id: c};
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _loadError = friendlySupabaseError(e);
      });
    }
  }

  double get _totalBalance =>
      _balances.fold(0, (sum, w) => sum + w.currentBalance);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = FinanceColors.slateInk(context);
    final muted = FinanceColors.muted(context);
    final border = FinanceColors.border(context);
    final now = DateTime.now();
    final shortMonth = formatIndonesianMonthYear(now).split(' ').first;

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_loadError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: BentoGlassBox(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _loadError!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: ink, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 16),
                BentoPushButton(
                  label: 'Coba Lagi',
                  icon: Icons.refresh,
                  backgroundColor: FinanceColors.indigo(context),
                  foregroundColor: Colors.white,
                  verticalLayout: false,
                  onPressed: _loadDashboard,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadDashboard,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Bento Hero Tile
                BentoGlassBox(
                  borderRadius: 24,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'SALDO TOTAL GABUNGAN',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: muted,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.4,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: FinanceColors.brutalYellow(context),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: border, width: 2),
                            ),
                            child: Text(
                              '${_balances.length} Dompet',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? const Color(0xFF713F12).withValues(alpha: 0.72)
                              : FinanceColors.brutalYellow(context),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: border, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: FinanceColors.shadow(context),
                              offset: const Offset(2, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  formatRupiah(_totalBalance),
                                  style: monoAmountStyle(
                                    context,
                                    fontSize: 28,
                                    color: ink,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              Icons.verified_user_outlined,
                              color: ink,
                              size: 22,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: BentoPushButton(
                              label: 'Pemasukan',
                              icon: Icons.add_circle_outline,
                              backgroundColor: FinanceColors.income(context),
                              foregroundColor: Colors.white,
                              onPressed: () => widget.onQuickAdd('income'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: BentoPushButton(
                              label: 'Pengeluaran',
                              icon: Icons.remove_circle_outline,
                              backgroundColor: FinanceColors.expense(context),
                              foregroundColor: Colors.white,
                              onPressed: () => widget.onQuickAdd('expense'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: BentoPushButton(
                              label: 'Transfer',
                              icon: Icons.swap_horiz_rounded,
                              backgroundColor: FinanceColors.indigo(context),
                              foregroundColor: Colors.white,
                              onPressed: () => widget.onQuickAdd('transfer'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Asymmetric Cashflow Bento Grid (Left Chart + Right Stacked Cards)
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: BentoGlassBox(
                          tint: BentoTint.sky,
                          borderRadius: 20,
                          padding: const EdgeInsets.all(14),
                          onTap: () => widget.onOpenHistory(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Arus Kas $shortMonth',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: FinanceColors.onTransferContainer(
                                        context,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      '${_summary.netCashflow >= 0 ? '+' : ''}${formatRupiah(_summary.netCashflow)}',
                                      style: monoAmountStyle(
                                        context,
                                        fontSize: 16,
                                        color: ink,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              BentoBarChart(
                                income: _summary.totalIncome,
                                expense: _summary.totalExpense,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          children: [
                            Expanded(
                              child: SummaryCard(
                                label: 'Pemasukan',
                                amount: _summary.totalIncome,
                                color: ink,
                                labelColor:
                                    FinanceColors.onIncomeContainer(context),
                                icon: Icons.north_east_rounded,
                                tint: BentoTint.mint,
                                onTap: () =>
                                    widget.onOpenHistory(type: 'income'),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Expanded(
                              child: SummaryCard(
                                label: 'Pengeluaran',
                                amount: _summary.totalExpense,
                                color: ink,
                                labelColor:
                                    FinanceColors.onExpenseContainer(context),
                                icon: Icons.south_east_rounded,
                                tint: BentoTint.coral,
                                onTap: () =>
                                    widget.onOpenHistory(type: 'expense'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Bento Wallet Grid (2-up + 1-wide)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Dompet Saya',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: ink,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: widget.onOpenMasterData,
                        icon: const Icon(Icons.chevron_right, size: 18),
                        iconAlignment: IconAlignment.end,
                        label: Text(
                          'Atur',
                          style: TextStyle(
                            color: FinanceColors.indigo(context),
                            fontWeight: FontWeight.w700,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                if (_balances.isEmpty)
                  BentoGlassBox(
                    child: Column(
                      children: [
                        Text(
                          'Belum ada dompet tercatat.',
                          style: TextStyle(
                            color: ink,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        BentoPushButton(
                          label: 'Tambah Dompet',
                          icon: Icons.add,
                          backgroundColor: FinanceColors.indigo(context),
                          foregroundColor: Colors.white,
                          verticalLayout: false,
                          onPressed: widget.onOpenMasterData,
                        ),
                      ],
                    ),
                  )
                else
                  _buildBentoWalletGrid(),
                const SizedBox(height: 18),

                // Recent Transactions Bento Tile
                BentoGlassBox(
                  borderRadius: 24,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Catatan Terbaru',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: ink,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () => widget.onOpenHistory(),
                            icon: const Icon(Icons.chevron_right, size: 18),
                            iconAlignment: IconAlignment.end,
                            label: Text(
                              'Semua',
                              style: TextStyle(
                                color: FinanceColors.indigo(context),
                                fontWeight: FontWeight.w700,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      if (_recentTransactions.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            'Belum ada transaksi pada bulan ini.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: muted,
                            ),
                          ),
                        )
                      else
                        ...List.generate(_recentTransactions.length, (i) {
                          final tx = _recentTransactions[i];
                          return Column(
                            children: [
                              if (i > 0)
                                Divider(
                                  height: 2,
                                  thickness: 2,
                                  color: border,
                                ),
                              TransactionTile(
                                item: tx,
                                standaloneCard: false,
                                walletName:
                                    _walletNames[tx.walletId] ?? 'Dompet',
                                targetWalletName: tx.targetWalletId != null
                                    ? _walletNames[tx.targetWalletId]
                                    : null,
                                category: tx.categoryId != null
                                    ? _categoryMap[tx.categoryId]
                                    : null,
                                onTap: () => widget.onOpenHistory(
                                  walletId: tx.walletId,
                                  type: tx.type,
                                ),
                              ),
                            ],
                          );
                        }),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Renders wallets in 2-column Bento rows, stretching an odd trailing wallet full-width.
  Widget _buildBentoWalletGrid() {
    final rows = <Widget>[];
    for (var i = 0; i < _balances.length; i += 2) {
      final hasPair = i + 1 < _balances.length;
      if (hasPair) {
        final left = _balances[i];
        final right = _balances[i + 1];
        rows.add(
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: WalletCard(
                    wallet: left,
                    onTap: () => widget.onOpenHistory(walletId: left.id),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: WalletCard(
                    wallet: right,
                    onTap: () => widget.onOpenHistory(walletId: right.id),
                  ),
                ),
              ],
            ),
          ),
        );
      } else {
        final wide = _balances[i];
        rows.add(
          WalletCard(
            wallet: wide,
            isWide: true,
            onTap: () => widget.onOpenHistory(walletId: wide.id),
          ),
        );
      }
      if (i + 2 < _balances.length) {
        rows.add(const SizedBox(height: 12));
      }
    }
    return Column(children: rows);
  }
}
