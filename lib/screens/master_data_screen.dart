import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../services.dart';
import '../utils/finance_ui.dart';
import '../utils/formatters.dart';
import '../widgets/bento_surface.dart';

class MasterDataScreen extends StatefulWidget {
  const MasterDataScreen({
    super.key,
    this.onDataChanged,
  });

  final VoidCallback? onDataChanged;

  @override
  State<MasterDataScreen> createState() => _MasterDataScreenState();
}

class _MasterDataScreenState extends State<MasterDataScreen> {
  final _walletService = WalletService();
  final _categoryService = CategoryService();

  List<WalletBalance> _wallets = const [];
  List<Category> _categories = const [];
  String _categoryTypeFilter = 'expense';
  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final results = await Future.wait([
        _walletService.getBalances(),
        _categoryService.getAll(),
      ]);
      if (!mounted) return;
      setState(() {
        _wallets = results[0] as List<WalletBalance>;
        _categories = results[1] as List<Category>;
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

  Future<void> _showWalletDialog({WalletBalance? existing}) async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: existing?.name ?? '');
    final balanceController = TextEditingController(
      text: existing == null
          ? '0'
          : (existing.initialBalance == existing.initialBalance.roundToDouble()
              ? existing.initialBalance.toStringAsFixed(0)
              : existing.initialBalance.toString()),
    );
    var selectedType = existing?.type ?? 'cash';

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        var submitting = false;
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(existing == null ? 'Tambah Dompet' : 'Edit Dompet'),
              content: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: nameController,
                      enabled: !submitting,
                      decoration: const InputDecoration(labelText: 'Nama Dompet'),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Nama wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: selectedType,
                      decoration: const InputDecoration(labelText: 'Tipe'),
                      items: const [
                        DropdownMenuItem(value: 'cash', child: Text('Tunai')),
                        DropdownMenuItem(value: 'bank', child: Text('Bank')),
                        DropdownMenuItem(
                          value: 'ewallet',
                          child: Text('E-Wallet'),
                        ),
                      ],
                      onChanged: submitting
                          ? null
                          : (value) {
                              if (value != null) {
                                setDialogState(() => selectedType = value);
                              }
                            },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: balanceController,
                      enabled: !submitting,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Saldo Awal',
                        prefixText: 'Rp ',
                      ),
                      validator: (v) => parseNonNegativeAmount(v ?? '') == null
                          ? 'Masukkan angka >= 0'
                          : null,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed:
                      submitting ? null : () => Navigator.pop(dialogContext),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  onPressed: submitting
                      ? null
                      : () async {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          final initialBalance =
                              parseNonNegativeAmount(balanceController.text) ??
                                  0;
                          setDialogState(() => submitting = true);
                          try {
                            final now = DateTime.now();
                            final wallet = Wallet(
                              id: existing?.id ?? '',
                              userId: existing?.userId ?? '',
                              name: nameController.text.trim(),
                              type: selectedType,
                              initialBalance: initialBalance,
                              createdAt: now,
                              updatedAt: now,
                            );
                            if (existing == null) {
                              await _walletService.create(wallet);
                            } else {
                              await _walletService.update(wallet);
                            }
                            if (dialogContext.mounted) {
                              Navigator.pop(dialogContext, true);
                            }
                          } catch (e) {
                            if (mounted) {
                              showAppSnackBar(
                                this.context,
                                friendlySupabaseError(e),
                                isError: true,
                              );
                            }
                            setDialogState(() => submitting = false);
                          }
                        },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();
    balanceController.dispose();

    if (saved == true && mounted) {
      showAppSnackBar(
        context,
        existing == null ? 'Dompet ditambahkan.' : 'Dompet diperbarui.',
      );
      widget.onDataChanged?.call();
      await _loadData();
    }
  }

  Future<void> _deleteWallet(WalletBalance wallet) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Dompet?'),
        content: Text(
          'Dompet "${wallet.name}" tidak bisa dihapus jika masih memiliki riwayat transaksi.',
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
      await _walletService.delete(wallet.id);
      if (!mounted) return;
      showAppSnackBar(context, 'Dompet dihapus.');
      widget.onDataChanged?.call();
      await _loadData();
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(context, friendlySupabaseError(e), isError: true);
    }
  }

  Future<void> _showCategoryDialog({Category? existing}) async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: existing?.name ?? '');
    var selectedType = existing?.type ?? _categoryTypeFilter;
    var selectedIcon = existing?.icon ?? 'category';

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        var submitting = false;
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final colors = Theme.of(context).colorScheme;
            return AlertDialog(
              title: Text(
                existing == null ? 'Tambah Kategori' : 'Edit Kategori',
              ),
              content: SizedBox(
                width: 360,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: nameController,
                          enabled: !submitting,
                          decoration: const InputDecoration(
                            labelText: 'Nama Kategori',
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Nama wajib diisi'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: selectedType,
                          decoration: const InputDecoration(labelText: 'Tipe'),
                          items: const [
                            DropdownMenuItem(
                              value: 'expense',
                              child: Text('Pengeluaran'),
                            ),
                            DropdownMenuItem(
                              value: 'income',
                              child: Text('Pemasukan'),
                            ),
                          ],
                          onChanged: submitting
                              ? null
                              : (value) {
                                  if (value != null) {
                                    setDialogState(() => selectedType = value);
                                  }
                                },
                        ),
                        const SizedBox(height: 16),
                        const Text('Pilih Ikon'),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: kCategoryIcons.entries.map((entry) {
                            final isSelected = entry.key == selectedIcon;
                            return InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: submitting
                                  ? null
                                  : () => setDialogState(
                                        () => selectedIcon = entry.key,
                                      ),
                              child: Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? colors.primaryContainer
                                      : colors.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(10),
                                  border: isSelected
                                      ? Border.all(
                                          color: colors.primary,
                                          width: 2,
                                        )
                                      : null,
                                ),
                                child: Icon(
                                  entry.value,
                                  color: isSelected
                                      ? colors.onPrimaryContainer
                                      : colors.onSurfaceVariant,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed:
                      submitting ? null : () => Navigator.pop(dialogContext),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  onPressed: submitting
                      ? null
                      : () async {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          setDialogState(() => submitting = true);
                          try {
                            final category = Category(
                              id: existing?.id ?? '',
                              userId: existing?.userId ?? '',
                              name: nameController.text.trim(),
                              type: selectedType,
                              icon: selectedIcon,
                              createdAt: existing?.createdAt ?? DateTime.now(),
                            );
                            if (existing == null) {
                              await _categoryService.create(category);
                            } else {
                              await _categoryService.update(category);
                            }
                            if (dialogContext.mounted) {
                              Navigator.pop(dialogContext, true);
                            }
                          } catch (e) {
                            if (mounted) {
                              showAppSnackBar(
                                this.context,
                                friendlySupabaseError(e),
                                isError: true,
                              );
                            }
                            setDialogState(() => submitting = false);
                          }
                        },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();

    if (saved == true && mounted) {
      showAppSnackBar(
        context,
        existing == null ? 'Kategori ditambahkan.' : 'Kategori diperbarui.',
      );
      widget.onDataChanged?.call();
      await _loadData();
    }
  }

  Future<void> _deleteCategory(Category category) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Kategori?'),
        content: Text(
          'Hapus kategori "${category.name}"? Transaksi lama akan tetap ada tanpa kategori.',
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
      await _categoryService.delete(category.id);
      if (!mounted) return;
      showAppSnackBar(context, 'Kategori dihapus.');
      widget.onDataChanged?.call();
      await _loadData();
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(context, friendlySupabaseError(e), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredCategories =
        _categories.where((c) => c.type == _categoryTypeFilter).toList();

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          BentoGlassBox(
            tint: BentoTint.neutral,
            borderRadius: 0,
            shadowOffset: 0,
            padding: EdgeInsets.zero,
            child: TabBar(
              indicatorColor: FinanceColors.indigo(context),
              indicatorWeight: 3,
              labelColor: FinanceColors.indigo(context),
              unselectedLabelColor: FinanceColors.muted(context),
              tabs: const [
                Tab(text: 'Dompet', icon: Icon(Icons.account_balance_wallet)),
                Tab(text: 'Kategori', icon: Icon(Icons.category_outlined)),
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
                                  onPressed: _loadData,
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    : TabBarView(
                        children: [
                          _buildWalletsTab(),
                          _buildCategoriesTab(filteredCategories),
                        ],
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildWalletsTab() {
    final border = FinanceColors.border(context);
    final ink = FinanceColors.slateInk(context);
    final muted = FinanceColors.muted(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_wallet_fab',
        onPressed: () => _showWalletDialog(),
        backgroundColor: FinanceColors.indigo(context),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: border, width: 2),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Dompet'),
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: _wallets.isEmpty
            ? ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  const SizedBox(height: 60),
                  BentoIconBadge(
                    icon: Icons.account_balance_wallet_outlined,
                    backgroundColor: FinanceColors.transferContainer(context),
                    iconColor: FinanceColors.onTransferContainer(context),
                    size: 56,
                    iconSize: 28,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Belum ada dompet. Tekan "Tambah Dompet" untuk mulai.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: FinanceColors.muted(context)),
                  ),
                ],
              )
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                itemCount: _wallets.length,
                itemBuilder: (context, index) {
                  final w = _wallets[index];
                  return Padding(
                    key: ValueKey(w.id),
                    padding: const EdgeInsets.only(bottom: 10),
                    child: BentoGlassBox(
                      borderRadius: 16,
                      shadowOffset: 2,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          BentoIconBadge(
                            icon: walletTypeIcon(w.type),
                            backgroundColor: walletTypeBg(context, w.type),
                            iconColor: walletTypeFg(context, w.type),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  w.name,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                    color: ink,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${walletTypeLabel(w.type)} · Awal: ${formatRupiah(w.initialBalance)}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: muted,
                                  ),
                                ),
                                Text(
                                  'Saat ini: ${formatRupiah(w.currentBalance)}',
                                  style: monoAmountStyle(
                                    context,
                                    fontSize: 14,
                                    color: ink,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          PopupMenuButton<String>(
                            tooltip: 'Aksi dompet',
                            onSelected: (action) {
                              if (action == 'edit') {
                                _showWalletDialog(existing: w);
                              }
                              if (action == 'delete') _deleteWallet(w);
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(value: 'edit', child: Text('Edit')),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text('Hapus'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }

  Widget _buildCategoriesTab(List<Category> filteredCategories) {
    final border = FinanceColors.border(context);
    final ink = FinanceColors.slateInk(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_category_fab',
        onPressed: () => _showCategoryDialog(),
        backgroundColor: FinanceColors.indigo(context),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: border, width: 2),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Kategori'),
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
          children: [
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'expense', label: Text('Pengeluaran')),
                ButtonSegment(value: 'income', label: Text('Pemasukan')),
              ],
              selected: {_categoryTypeFilter},
              onSelectionChanged: (selection) =>
                  setState(() => _categoryTypeFilter = selection.first),
            ),
            const SizedBox(height: 16),
            if (filteredCategories.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 48),
                child: Column(
                  children: [
                    BentoIconBadge(
                      icon: Icons.category_outlined,
                      backgroundColor: FinanceColors.transferContainer(context),
                      iconColor: FinanceColors.onTransferContainer(context),
                      size: 56,
                      iconSize: 28,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Belum ada kategori untuk tipe ini.',
                      style: TextStyle(color: FinanceColors.muted(context)),
                    ),
                  ],
                ),
              )
            else
              ...filteredCategories.map((c) {
                return Padding(
                  key: ValueKey(c.id),
                  padding: const EdgeInsets.only(bottom: 10),
                  child: BentoGlassBox(
                    borderRadius: 16,
                    shadowOffset: 2,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        BentoIconBadge(
                          icon: categoryIconData(c.icon),
                          backgroundColor:
                              FinanceColors.txContainerColor(context, c.type),
                          iconColor:
                              FinanceColors.txOnContainerColor(context, c.type),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                c.name,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                  color: ink,
                                ),
                              ),
                              Text(
                                txTypeLabel(c.type),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color:
                                      FinanceColors.txTypeColor(context, c.type),
                                ),
                              ),
                            ],
                          ),
                        ),
                        PopupMenuButton<String>(
                          tooltip: 'Aksi kategori',
                          onSelected: (action) {
                            if (action == 'edit') {
                              _showCategoryDialog(existing: c);
                            }
                            if (action == 'delete') _deleteCategory(c);
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: 'edit', child: Text('Edit')),
                            PopupMenuItem(
                              value: 'delete',
                              child: Text('Hapus'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
