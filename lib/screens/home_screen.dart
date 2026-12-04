import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/supabase_service.dart';
import '../utils/finance_ui.dart';
import '../utils/formatters.dart';
import '../widgets/bento_surface.dart';
import 'dashboard_screen.dart';
import 'master_data_screen.dart';
import 'quick_add_transaction_screen.dart';
import 'transaction_history_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  int _refreshVersion = 0;
  String? _historyWalletFilter;
  String? _historyTypeFilter;
  bool _isSigningOut = false;

  void _bumpRefresh() {
    setState(() => _refreshVersion++);
  }

  Future<void> _openQuickAdd({String initialType = 'expense'}) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => QuickAddTransactionScreen(initialType: initialType),
      ),
    );
    if (saved == true && mounted) {
      _bumpRefresh();
    }
  }

  void _openHistory({String? walletId, String? type}) {
    setState(() {
      _historyWalletFilter = walletId;
      _historyTypeFilter = type;
      _selectedIndex = 1;
    });
  }

  void _selectTab(int index) {
    setState(() {
      if (index == 1 && _selectedIndex != 1) {
        _historyWalletFilter = null;
        _historyTypeFilter = null;
      }
      _selectedIndex = index;
    });
  }

  Future<void> _signOut() async {
    setState(() => _isSigningOut = true);
    try {
      await SupabaseService.signOut();
    } on AuthException catch (e) {
      if (!mounted) return;
      showAppSnackBar(context, e.message, isError: true);
    } catch (_) {
      if (!mounted) return;
      showAppSnackBar(context, 'Gagal keluar dari akun.', isError: true);
    } finally {
      if (mounted) {
        setState(() => _isSigningOut = false);
      }
    }
  }

  static const _titles = ['Catatan Keuangan', 'Riwayat Transaksi', 'Master Data'];

  @override
  Widget build(BuildContext context) {
    final user = SupabaseService.currentUser;

    final body = switch (_selectedIndex) {
      0 => DashboardScreen(
          refreshVersion: _refreshVersion,
          onQuickAdd: (type) => _openQuickAdd(initialType: type),
          onOpenHistory: _openHistory,
          onOpenMasterData: () => _selectTab(2),
        ),
      1 => TransactionHistoryScreen(
          initialWalletId: _historyWalletFilter,
          initialType: _historyTypeFilter,
          refreshVersion: _refreshVersion,
          onDataChanged: _bumpRefresh,
        ),
      _ => MasterDataScreen(onDataChanged: _bumpRefresh),
    };

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 680;
        return BentoCanvas(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            floatingActionButton: _selectedIndex == 1
                ? FloatingActionButton.extended(
                    onPressed: () => _openQuickAdd(),
                    backgroundColor: FinanceColors.indigo(context),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        color: FinanceColors.border(context),
                        width: 2,
                      ),
                    ),
                    icon: const Icon(Icons.add),
                    label: const Text('Catat'),
                  )
                : null,
            bottomNavigationBar: isWide
                ? null
                : _BentoBottomDock(
                    selectedIndex: _selectedIndex,
                    onSelected: _selectTab,
                  ),
            body: SafeArea(
              child: Column(
                children: [
                  _BentoHeader(
                    title: _titles[_selectedIndex],
                    subtitle: user?.email != null
                        ? 'Tersinkron • ${user!.email}'
                        : 'Tersinkron • Pribadi',
                    isSigningOut: _isSigningOut,
                    onOpenMasterData: () => _selectTab(2),
                    onSignOut: _signOut,
                  ),
                  Expanded(
                    child: isWide
                        ? Row(
                            children: [
                              _BentoSideRail(
                                selectedIndex: _selectedIndex,
                                onSelected: _selectTab,
                              ),
                              Container(
                                width: 2,
                                color: FinanceColors.border(context),
                              ),
                              Expanded(child: body),
                            ],
                          )
                        : body,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BentoHeader extends StatelessWidget {
  const _BentoHeader({
    required this.title,
    required this.subtitle,
    required this.isSigningOut,
    required this.onOpenMasterData,
    required this.onSignOut,
  });

  final String title;
  final String subtitle;
  final bool isSigningOut;
  final VoidCallback onOpenMasterData;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final headerBg = isDark
        ? const Color(0xFF0F172A).withValues(alpha: 0.78)
        : const Color(0xFFFFFDF5).withValues(alpha: 0.88);
    final border = FinanceColors.border(context);
    final ink = FinanceColors.slateInk(context);

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: headerBg,
            border: Border(bottom: BorderSide(color: border, width: 2)),
          ),
          child: Row(
            children: [
              BentoIconBadge(
                icon: Icons.account_balance_wallet_outlined,
                backgroundColor: FinanceColors.brutalYellow(context),
                iconColor: FinanceColors.slateInk(context),
                withShadow: true,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: FinanceColors.muted(context),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _HeaderCircleAction(
                tooltip: 'Kelola Dompet dan Kategori',
                icon: Icons.tune,
                onTap: onOpenMasterData,
              ),
              const SizedBox(width: 8),
              _HeaderCircleAction(
                tooltip: 'Keluar',
                icon: Icons.logout_rounded,
                isLoading: isSigningOut,
                onTap: isSigningOut ? null : onSignOut,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderCircleAction extends StatelessWidget {
  const _HeaderCircleAction({
    required this.tooltip,
    required this.icon,
    this.isLoading = false,
    this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final bool isLoading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark
        ? const Color(0xFF1E293B).withValues(alpha: 0.78)
        : FinanceColors.transferContainer(context);
    final border = FinanceColors.border(context);

    return Tooltip(
      message: tooltip,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: border, width: 2),
          boxShadow: [
            BoxShadow(
              color: FinanceColors.shadow(context),
              offset: const Offset(2, 2),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Center(
              child: isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      icon,
                      size: 20,
                      color: FinanceColors.slateInk(context),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BentoBottomDock extends StatelessWidget {
  const _BentoBottomDock({
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dockBg = isDark
        ? const Color(0xFF0F172A).withValues(alpha: 0.85)
        : Colors.white.withValues(alpha: 0.80);
    final border = FinanceColors.border(context);

    const items = [
      (Icons.home_outlined, Icons.home, 'Beranda'),
      (Icons.receipt_long_outlined, Icons.receipt_long, 'Riwayat'),
      (Icons.folder_outlined, Icons.folder, 'Master Data'),
    ];

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          decoration: BoxDecoration(
            color: dockBg,
            border: Border(top: BorderSide(color: border, width: 2)),
          ),
          padding: EdgeInsets.fromLTRB(
            16,
            8,
            16,
            8 + MediaQuery.paddingOf(context).bottom,
          ),
          child: Row(
            children: List.generate(items.length, (i) {
              final active = i == selectedIndex;
              final (icon, activeIcon, label) = items[i];
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(left: i == 0 ? 0 : 8),
                  child: _DockNavItem(
                    label: label,
                    icon: active ? activeIcon : icon,
                    active: active,
                    onTap: () => onSelected(i),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _DockNavItem extends StatelessWidget {
  const _DockNavItem({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final border = FinanceColors.border(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeBg = isDark
        ? const Color(0xFF713F12)
        : FinanceColors.brutalYellow(context);
    final activeFg = FinanceColors.slateInk(context);
    final muted = FinanceColors.muted(context);

    return Container(
      constraints: const BoxConstraints(minHeight: 50),
      decoration: active
          ? BoxDecoration(
              color: activeBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: border, width: 2),
              boxShadow: [
                BoxShadow(
                  color: FinanceColors.shadow(context),
                  offset: const Offset(2, 2),
                ),
              ],
            )
          : null,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 20, color: active ? activeFg : muted),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: active ? activeFg : muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BentoSideRail extends StatelessWidget {
  const _BentoSideRail({
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final railBg = isDark
        ? const Color(0xFF0F172A).withValues(alpha: 0.72)
        : Colors.white.withValues(alpha: 0.68);

    const items = [
      (Icons.home_outlined, Icons.home, 'Beranda'),
      (Icons.receipt_long_outlined, Icons.receipt_long, 'Riwayat'),
      (Icons.folder_outlined, Icons.folder, 'Master Data'),
    ];

    return Container(
      width: 112,
      color: railBg,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
      child: Column(
        children: List.generate(items.length, (i) {
          final active = i == selectedIndex;
          final (icon, activeIcon, label) = items[i];
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _DockNavItem(
              label: label,
              icon: active ? activeIcon : icon,
              active: active,
              onTap: () => onSelected(i),
            ),
          );
        }),
      ),
    );
  }
}
