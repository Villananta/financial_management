import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../services.dart';
import '../utils/finance_ui.dart';
import '../utils/formatters.dart';
import '../widgets/bento_surface.dart';
import '../widgets/transaction_tile.dart';
import 'quick_add_transaction_screen.dart';

class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({
    super.key,
    this.initialWalletId,
    this.initialType,
    this.refreshVersion = 0,
    this.onDataChanged,
  });

  final String? initialWalletId;
  final String? initialType;
  final int refreshVersion;
  final VoidCallback? onDataChanged;

  @override
  State<TransactionHistoryScreen> createState() =>
      _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
  final _txService = TransactionService();
  final _walletService = WalletService();
  final _categoryService = CategoryService();

  late DateTime _selectedMonth;
  String? _walletId;
  String? _categoryId;
  String? _type;

  List<TransactionItem> _transactions = const [];
  Map<String, Wallet> _walletMap = const {};
  Map<String, Category> _categoryMap = const {};
  List<Wallet> _wallets = const [];
  List<Category> _categories = const [];
  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month, 1);
    _walletId = widget.initialWalletId;
    _type = widget.initialType;
    _loadAll();
  }

  @override
  void didUpdateWidget(covariant TransactionHistoryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final filterChanged = oldWidget.initialWalletId != widget.initialWalletId ||
        oldWidget.initialType != widget.initialType;
    if (filterChanged) {
      _walletId = widget.initialWalletId;
      _type = widget.initialType;
    }
    if (filterChanged || oldWidget.refreshVersion != widget.refreshVersion) {
      _loadAll();
    }
  }

  DateTime get _monthStart =>
      DateTime(_selectedMonth.year, _selectedMonth.month, 1);

  DateTime get _monthEnd =>
      DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0);

  Future<void> _loadAll() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final results = await Future.wait([
        _walletService.getAll(),
        _categoryService.getAll(),
        _txService.getAll(
          startDate: _monthStart,
          endDate: _monthEnd,
          walletId: _walletId,
          categoryId: _categoryId,
          type: _type,
        ),
      ]);

      if (!mounted) return;
      final wallets = results[0] as List<Wallet>;
      final categories = results[1] as List<Category>;
      final txs = results[2] as List<TransactionItem>;

      setState(() {
        _wallets = wallets;
        _categories = categories;
        _walletMap = {for (final w in wallets) w.id: w};
        _categoryMap = {for (final c in categories) c.id: c};
        _transactions = txs;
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

  void _shiftMonth(int delta) {
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month + delta,
        1,
      );
    });
    _loadAll();
  }

  void _resetFilters() {
    setState(() {
      _walletId = null;
      _categoryId = null;
      _type = null;
    });
    _loadAll();
  }

  Future<void> _editTransaction(TransactionItem item) async {
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => QuickAddTransactionScreen(existing: item),
      ),
    );
    if (updated == true) {
      widget.onDataChanged?.call();
      await _loadAll();
    }
  }

  Future<void> _deleteTransaction(TransactionItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Transaksi?'),
        content: Text(
          'Hapus transaksi ${txTypeLabel(item.type)} sebesar ${formatRupiah(item.amount)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await _txService.delete(item.id);
      if (!mounted) return;
      showAppSnackBar(context, 'Transaksi dihapus.');
      widget.onDataChanged?.call();
      await _loadAll();
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(context, friendlySupabaseError(e), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasExtraFilter =
        _walletId != null || _categoryId != null || _type != null;

    final border = FinanceColors.border(context);
    final ink = FinanceColors.slateInk(context);
    final muted = FinanceColors.muted(context);

    return Column(
      children: [
        BentoGlassBox(
          tint: BentoTint.neutral,
          borderRadius: 0,
          shadowOffset: 0,
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    tooltip: 'Bulan sebelumnya',
                    onPressed: () => _shiftMonth(-1),
                    icon: Icon(Icons.chevron_left, color: ink),
                  ),
                  TextButton(
                    onPressed: () {
                      final now = DateTime.now();
                      setState(() {
                        _selectedMonth = DateTime(now.year, now.month, 1);
                      });
                      _loadAll();
                    },
                    child: Text(
                      formatIndonesianMonthYear(_selectedMonth),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Bulan berikutnya',
                    onPressed: () => _shiftMonth(1),
                    icon: Icon(Icons.chevron_right, color: ink),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _FilterChipDropdown<String?>(
                      label: _type == null ? 'Tipe' : txTypeLabel(_type!),
                      selected: _type != null,
                      value: _type,
                      items: const [
                        DropdownMenuItem(value: null, child: Text('Semua Tipe')),
                        DropdownMenuItem(
                          value: 'expense',
                          child: Text('Pengeluaran'),
                        ),
                        DropdownMenuItem(
                          value: 'income',
                          child: Text('Pemasukan'),
                        ),
                        DropdownMenuItem(
                          value: 'transfer',
                          child: Text('Transfer'),
                        ),
                      ],
                      onChanged: (val) {
                        setState(() => _type = val);
                        _loadAll();
                      },
                    ),
                    const SizedBox(width: 8),
                    _FilterChipDropdown<String?>(
                      label: _walletId == null
                          ? 'Dompet'
                          : (_walletMap[_walletId]?.name ?? 'Dompet'),
                      selected: _walletId != null,
                      value: _walletId,
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('Semua Dompet'),
                        ),
                        ..._wallets.map(
                          (w) => DropdownMenuItem(
                            value: w.id,
                            child: Text(w.name),
                          ),
                        ),
                      ],
                      onChanged: (val) {
                        setState(() => _walletId = val);
                        _loadAll();
                      },
                    ),
                    const SizedBox(width: 8),
                    _FilterChipDropdown<String?>(
                      label: _categoryId == null
                          ? 'Kategori'
                          : (_categoryMap[_categoryId]?.name ?? 'Kategori'),
                      selected: _categoryId != null,
                      value: _categoryId,
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('Semua Kategori'),
                        ),
                        ..._categories.map(
                          (c) => DropdownMenuItem(
                            value: c.id,
                            child: Text(c.name),
                          ),
                        ),
                      ],
                      onChanged: (val) {
                        setState(() => _categoryId = val);
                        _loadAll();
                      },
                    ),
                    if (hasExtraFilter) ...[
                      const SizedBox(width: 8),
                      ActionChip(
                        avatar: Icon(Icons.close, size: 16, color: muted),
                        label: Text('Reset', style: TextStyle(color: ink, fontWeight: FontWeight.w600)),
                        side: BorderSide(color: border, width: 1.5),
                        backgroundColor: Colors.white.withValues(alpha: 0.8),
                        onPressed: _resetFilters,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _loadError != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: BentoGlassBox(
                          tint: BentoTint.coral,
                          borderRadius: 24,
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(_loadError!, textAlign: TextAlign.center, style: TextStyle(color: FinanceColors.expense(context), fontWeight: FontWeight.w600)),
                              const SizedBox(height: 16),
                              BentoPushButton(
                                label: 'Coba Lagi',
                                icon: Icons.refresh,
                                backgroundColor: FinanceColors.indigo(context),
                                foregroundColor: Colors.white,
                                verticalLayout: false,
                                onPressed: _loadAll,
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadAll,
                      child: _transactions.isEmpty
                          ? ListView(
                              padding: const EdgeInsets.all(24),
                              children: [
                                const SizedBox(height: 56),
                                BentoIconBadge(
                                  icon: Icons.receipt_long_outlined,
                                  backgroundColor: FinanceColors.transferContainer(context),
                                  iconColor: FinanceColors.onTransferContainer(context),
                                  size: 56,
                                  iconSize: 28,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'Belum ada transaksi pada periode atau filter ini.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: FinanceColors.muted(context),
                                    fontSize: 15,
                                  ),
                                ),
                                if (hasExtraFilter) ...[
                                  const SizedBox(height: 16),
                                  Center(
                                    child: BentoPushButton(
                                      label: 'Reset Filter',
                                      icon: Icons.filter_alt_off_rounded,
                                      backgroundColor: FinanceColors.indigo(context),
                                      foregroundColor: Colors.white,
                                      verticalLayout: false,
                                      onPressed: _resetFilters,
                                    ),
                                  ),
                                ],
                              ],
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                12,
                                16,
                                88,
                              ),
                              itemCount: _transactions.length,
                              itemBuilder: (context, index) {
                                final tx = _transactions[index];
                                return TransactionTile(
                                  item: tx,
                                  walletName: _walletMap[tx.walletId]?.name ??
                                      'Dompet',
                                  targetWalletName: tx.targetWalletId != null
                                      ? _walletMap[tx.targetWalletId]?.name
                                      : null,
                                  category: tx.categoryId != null
                                      ? _categoryMap[tx.categoryId]
                                      : null,
                                  onEdit: () => _editTransaction(tx),
                                  onDelete: () => _deleteTransaction(tx),
                                );
                              },
                            ),
                    ),
        ),
      ],
    );
  }
}

class _FilterChipDropdown<T> extends StatelessWidget {
  const _FilterChipDropdown({
    required this.label,
    required this.selected,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final bool selected;
  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    final ink = FinanceColors.slateInk(context);
    final muted = FinanceColors.muted(context);
    return PopupMenuButton<T>(
      initialValue: value,
      onSelected: onChanged,
      itemBuilder: (_) => items
          .map(
            (item) => PopupMenuItem<T>(
              value: item.value as T,
              child: item.child,
            ),
          )
          .toList(),
      child: Chip(
        side: BorderSide(color: FinanceColors.border(context), width: 1.5),
        backgroundColor: selected
            ? FinanceColors.transferContainer(context)
            : Colors.white.withValues(alpha: 0.85),
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: selected
                    ? FinanceColors.onTransferContainer(context)
                    : ink,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.arrow_drop_down,
              size: 18,
              color: selected
                  ? FinanceColors.onTransferContainer(context)
                  : muted,
            ),
          ],
        ),
      ),
    );
  }
}
