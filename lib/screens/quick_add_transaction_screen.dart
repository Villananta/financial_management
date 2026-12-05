import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../services.dart';
import '../utils/finance_ui.dart';
import '../utils/formatters.dart';
import '../widgets/bento_surface.dart';

class QuickAddTransactionScreen extends StatefulWidget {
  const QuickAddTransactionScreen({
    super.key,
    this.existing,
    this.initialType = 'expense',
    this.initialWalletId,
    this.initialWallets,
    this.initialCategories,
    this.onSubmit,
  });

  final TransactionItem? existing;
  final String initialType;
  final String? initialWalletId;

  /// Optional preloaded data & submit override for testing without live Supabase.
  final List<Wallet>? initialWallets;
  final List<Category>? initialCategories;
  final Future<void> Function(TransactionItem item, bool isEdit)? onSubmit;

  @override
  State<QuickAddTransactionScreen> createState() =>
      _QuickAddTransactionScreenState();
}

class _QuickAddTransactionScreenState extends State<QuickAddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  final _walletService = WalletService();
  final _categoryService = CategoryService();
  final _txService = TransactionService();

  late String _type;
  late DateTime _selectedDate;
  String? _walletId;
  String? _targetWalletId;
  String? _categoryId;

  List<Wallet> _wallets = const [];
  List<Category> _categories = const [];
  bool _isLoadingData = true;
  bool _isSaving = false;
  String? _loadError;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    if (existing != null) {
      _type = existing.type;
      _selectedDate = existing.transactionDate;
      _walletId = existing.walletId;
      _targetWalletId = existing.targetWalletId;
      _categoryId = existing.categoryId;
      _amountController.text = existing.amount == existing.amount.roundToDouble()
          ? existing.amount.toStringAsFixed(0)
          : existing.amount.toString();
      _noteController.text = existing.note ?? '';
    } else {
      _type = widget.initialType;
      _selectedDate = DateTime.now();
      _walletId = widget.initialWalletId;
    }

    if (widget.initialWallets != null && widget.initialCategories != null) {
      _wallets = widget.initialWallets!;
      _categories = widget.initialCategories!;
      _isLoadingData = false;
      _syncDefaults();
    } else {
      _loadInitialData();
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    setState(() {
      _isLoadingData = true;
      _loadError = null;
    });
    try {
      final results = await Future.wait([
        _walletService.getAll(),
        _categoryService.getAll(),
      ]);
      if (!mounted) return;
      setState(() {
        _wallets = results[0] as List<Wallet>;
        _categories = results[1] as List<Category>;
        _isLoadingData = false;
        _syncDefaults();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingData = false;
        _loadError = friendlySupabaseError(e);
      });
    }
  }

  void _syncDefaults() {
    if (_wallets.isNotEmpty) {
      final walletIds = _wallets.map((w) => w.id).toSet();
      if (_walletId == null || !walletIds.contains(_walletId)) {
        _walletId = _wallets.first.id;
      }
      if (_type == 'transfer') {
        if (_targetWalletId == null ||
            _targetWalletId == _walletId ||
            !walletIds.contains(_targetWalletId)) {
          _targetWalletId = _wallets
              .where((w) => w.id != _walletId)
              .map((w) => w.id)
              .firstOrNull;
        }
      } else {
        _targetWalletId = null;
      }
    }

    if (_type == 'transfer') {
      _categoryId = null;
    } else {
      final filtered = _categoriesForCurrentType;
      if (_categoryId != null && !filtered.any((c) => c.id == _categoryId)) {
        _categoryId = null;
      }
    }
  }

  List<Category> get _categoriesForCurrentType =>
      _categories.where((c) => c.type == _type).toList();

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _submit() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;
    if (_walletId == null) {
      showAppSnackBar(context, 'Pilih dompet terlebih dahulu.', isError: true);
      return;
    }
    if (_type == 'transfer' &&
        (_targetWalletId == null || _targetWalletId == _walletId)) {
      showAppSnackBar(
        context,
        'Dompet tujuan wajib diisi dan berbeda dari dompet asal.',
        isError: true,
      );
      return;
    }

    final amount = parsePositiveAmount(_amountController.text);
    if (amount == null) return;

    final now = DateTime.now();
    final existing = widget.existing;
    final item = TransactionItem(
      id: existing?.id ?? '',
      userId: existing?.userId ?? '',
      walletId: _walletId!,
      targetWalletId: _type == 'transfer' ? _targetWalletId : null,
      categoryId: _type == 'transfer' ? null : _categoryId,
      type: _type,
      amount: amount,
      note: _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
      transactionDate: _selectedDate,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );

    setState(() => _isSaving = true);
    try {
      if (widget.onSubmit != null) {
        await widget.onSubmit!(item, _isEdit);
      } else if (_isEdit) {
        await _txService.update(item);
      } else {
        await _txService.create(item);
      }
      if (!mounted) return;
      showAppSnackBar(
        context,
        _isEdit ? 'Transaksi diperbarui.' : 'Transaksi disimpan.',
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(context, friendlySupabaseError(e), isError: true);
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final needsTwoWallets = _type == 'transfer' && _wallets.length < 2;
    final noWallets = _wallets.isEmpty;

    return BentoCanvas(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          shape: Border(
            bottom: BorderSide(color: FinanceColors.border(context), width: 2),
          ),
          title: Text(
            _isEdit ? 'Edit Transaksi' : 'Catat Transaksi',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: FinanceColors.slateInk(context),
            ),
          ),
        ),
        body: SafeArea(
          child: _isLoadingData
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
                                onPressed: _loadInitialData,
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 560),
                          child: BentoGlassBox(
                            borderRadius: 24,
                            padding: const EdgeInsets.all(16),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (noWallets || needsTwoWallets)
                                    BentoGlassBox(
                                      tint: BentoTint.coral,
                                      borderRadius: 16,
                                      padding: const EdgeInsets.all(12),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.warning_amber_rounded,
                                            color: FinanceColors.expense(context),
                                            size: 20,
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Text(
                                              noWallets
                                                  ? 'Belum ada dompet. Tambahkan dompet di menu Kelola terlebih dahulu.'
                                                  : 'Transfer butuh minimal 2 dompet berbeda. Tambahkan dompet lain di menu Kelola.',
                                              style: TextStyle(
                                                color: FinanceColors.expense(context),
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  if (noWallets || needsTwoWallets) const SizedBox(height: 16),
                                  SegmentedButton<String>(
                                segments: const [
                                  ButtonSegment(
                                    value: 'expense',
                                    label: Text('Pengeluaran'),
                                    icon: Icon(Icons.north_east_rounded),
                                  ),
                                  ButtonSegment(
                                    value: 'income',
                                    label: Text('Pemasukan'),
                                    icon: Icon(Icons.south_west_rounded),
                                  ),
                                  ButtonSegment(
                                    value: 'transfer',
                                    label: Text('Transfer'),
                                    icon: Icon(Icons.swap_horiz_rounded),
                                  ),
                                ],
                                selected: {_type},
                                onSelectionChanged: _isSaving
                                    ? null
                                    : (selection) {
                                        setState(() {
                                          _type = selection.first;
                                          _syncDefaults();
                                        });
                                      },
                              ),
                              const SizedBox(height: 16),
                              if (noWallets || needsTwoWallets)
                                Card(
                                  color: colors.errorContainer,
                                  margin: const EdgeInsets.only(bottom: 16),
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Text(
                                      noWallets
                                          ? 'Belum ada dompet. Tambahkan dompet di menu Kelola terlebih dahulu.'
                                          : 'Transfer butuh minimal 2 dompet berbeda. Tambahkan dompet lain di menu Kelola.',
                                      style: TextStyle(
                                        color: colors.onErrorContainer,
                                      ),
                                    ),
                                  ),
                                ),
                              TextFormField(
                                controller: _amountController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                                textInputAction: TextInputAction.next,
                                enabled: !_isSaving,
                                decoration: InputDecoration(
                                  labelText: 'Nominal',
                                  prefixText: 'Rp ',
                                  hintText: '50000',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide(color: FinanceColors.border(context), width: 2),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide(color: FinanceColors.border(context), width: 2),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide(color: FinanceColors.indigo(context), width: 2),
                                  ),
                                  filled: true,
                                  fillColor: Colors.white.withValues(alpha: 0.9),
                                ),
                                validator: (value) {
                                  if (parsePositiveAmount(value ?? '') ==
                                      null) {
                                    return 'Masukkan nominal lebih dari 0';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              DropdownButtonFormField<String>(
                                initialValue: _walletId,
                                decoration: InputDecoration(
                                  labelText: _type == 'transfer'
                                      ? 'Dari Dompet'
                                      : 'Dompet',
                                  prefixIcon: Icon(Icons.account_balance_wallet_outlined, color: FinanceColors.muted(context)),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide(color: FinanceColors.border(context), width: 2),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide(color: FinanceColors.border(context), width: 2),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide(color: FinanceColors.indigo(context), width: 2),
                                  ),
                                  filled: true,
                                  fillColor: Colors.white.withValues(alpha: 0.9),
                                ),
                                items: _wallets
                                    .map(
                                      (w) => DropdownMenuItem(
                                        value: w.id,
                                        child: Text(w.name),
                                      ),
                                    )
                                    .toList(),
                                onChanged: _isSaving || noWallets
                                    ? null
                                    : (value) {
                                        setState(() {
                                          _walletId = value;
                                          if (_type == 'transfer' &&
                                              _targetWalletId == value) {
                                            _targetWalletId = _wallets
                                                .where((w) => w.id != value)
                                                .map((w) => w.id)
                                                .firstOrNull;
                                          }
                                        });
                                      },
                                validator: (value) => value == null
                                    ? 'Dompet wajib dipilih'
                                    : null,
                              ),
                              if (_type == 'transfer') ...[
                                const SizedBox(height: 16),
                                DropdownButtonFormField<String>(
                                  key: ValueKey('target_${_walletId ?? ''}'),
                                  initialValue: _targetWalletId,
                                  decoration: InputDecoration(
                                    labelText: 'Ke Dompet',
                                    prefixIcon: Icon(Icons.login_rounded, color: FinanceColors.muted(context)),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(color: FinanceColors.border(context), width: 2),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(color: FinanceColors.border(context), width: 2),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(color: FinanceColors.indigo(context), width: 2),
                                    ),
                                    filled: true,
                                    fillColor: Colors.white.withValues(alpha: 0.9),
                                  ),
                                  items: _wallets
                                      .where((w) => w.id != _walletId)
                                      .map(
                                        (w) => DropdownMenuItem(
                                          value: w.id,
                                          child: Text(w.name),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: _isSaving || needsTwoWallets
                                      ? null
                                      : (value) => setState(
                                            () => _targetWalletId = value,
                                          ),
                                  validator: (value) {
                                    if (_type != 'transfer') return null;
                                    if (value == null || value == _walletId) {
                                      return 'Pilih dompet tujuan yang berbeda';
                                    }
                                    return null;
                                  },
                                ),
                              ] else ...[
                                const SizedBox(height: 16),
                                DropdownButtonFormField<String?>(
                                  key: ValueKey('category_$_type'),
                                  initialValue: _categoryId,
                                  decoration: InputDecoration(
                                    labelText: 'Kategori (Opsional)',
                                    prefixIcon: Icon(Icons.category_outlined, color: FinanceColors.muted(context)),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(color: FinanceColors.border(context), width: 2),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(color: FinanceColors.border(context), width: 2),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(color: FinanceColors.indigo(context), width: 2),
                                    ),
                                    filled: true,
                                    fillColor: Colors.white.withValues(alpha: 0.9),
                                  ),
                                  items: [
                                    const DropdownMenuItem<String?>(
                                      value: null,
                                      child: Text('Tanpa kategori'),
                                    ),
                                    ..._categoriesForCurrentType.map(
                                      (c) => DropdownMenuItem<String?>(
                                        value: c.id,
                                        child: Row(
                                          children: [
                                            Icon(
                                              categoryIconData(c.icon),
                                              size: 18,
                                            ),
                                            const SizedBox(width: 8),
                                            Text(c.name),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                  onChanged: _isSaving
                                      ? null
                                      : (value) =>
                                          setState(() => _categoryId = value),
                                ),
                              ],
                              const SizedBox(height: 16),
                              InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: _isSaving ? null : _pickDate,
                                child: InputDecorator(
                                  decoration: InputDecoration(
                                    labelText: 'Tanggal Transaksi',
                                    prefixIcon: Icon(Icons.calendar_today, color: FinanceColors.muted(context)),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(color: FinanceColors.border(context), width: 2),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(color: FinanceColors.border(context), width: 2),
                                    ),
                                    filled: true,
                                    fillColor: Colors.white.withValues(alpha: 0.9),
                                  ),
                                  child: Text(
                                    formatIndonesianDate(_selectedDate),
                                    style: TextStyle(color: FinanceColors.slateInk(context)),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _noteController,
                                textInputAction: TextInputAction.done,
                                enabled: !_isSaving,
                                maxLines: 2,
                                decoration: InputDecoration(
                                  labelText: 'Catatan (Opsional)',
                                  prefixIcon: Icon(Icons.notes_outlined, color: FinanceColors.muted(context)),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide(color: FinanceColors.border(context), width: 2),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide(color: FinanceColors.border(context), width: 2),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide(color: FinanceColors.indigo(context), width: 2),
                                  ),
                                  filled: true,
                                  fillColor: Colors.white.withValues(alpha: 0.9),
                                ),
                              ),
                              const SizedBox(height: 24),
                              BentoPushButton(
                                label: _isSaving
                                    ? 'Menyimpan...'
                                    : (_isEdit
                                        ? 'Simpan Perubahan'
                                        : 'Simpan Transaksi'),
                                icon: Icons.check_circle_outline,
                                backgroundColor: FinanceColors.indigo(context),
                                foregroundColor: Colors.white,
                                verticalLayout: false,
                                onPressed: _isSaving ||
                                        noWallets ||
                                        needsTwoWallets
                                    ? null
                                    : _submit,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
      ),
    ),
    );
  }
}
