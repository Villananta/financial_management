import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../utils/finance_ui.dart';
import '../utils/formatters.dart';
import 'bento_surface.dart';

/// Compact transaction row matching the Bento × Brutal list style (inside BentoGlassBox or standalone).
class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.item,
    required this.walletName,
    this.targetWalletName,
    this.category,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.standaloneCard = true,
  });

  final TransactionItem item;
  final String walletName;
  final String? targetWalletName;
  final Category? category;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final bool standaloneCard;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final typeColor = FinanceColors.txTypeColor(context, item.type);
    final badgeBg = FinanceColors.txContainerColor(context, item.type);
    final badgeFg = FinanceColors.txOnContainerColor(context, item.type);

    final String title;
    final IconData leadingIcon;
    final String subtitlePrefix;
    if (item.isTransfer) {
      title = '$walletName → ${targetWalletName ?? 'Dompet tujuan'}';
      leadingIcon = Icons.swap_horiz_rounded;
      subtitlePrefix = formatIndonesianDate(item.transactionDate);
    } else {
      title = category?.name ?? txTypeLabel(item.type);
      leadingIcon = category != null
          ? categoryIconData(category!.icon)
          : txTypeIcon(item.type);
      subtitlePrefix =
          '$walletName • ${formatIndonesianDate(item.transactionDate)}';
    }

    final subtitle = (item.note != null && item.note!.trim().isNotEmpty)
        ? '$subtitlePrefix · ${item.note!.trim()}'
        : subtitlePrefix;

    final prefix = switch (item.type) {
      'income' => '+',
      'expense' => '-',
      _ => '',
    };

    final row = InkWell(
      key: standaloneCard ? null : ValueKey(item.id),
      borderRadius: BorderRadius.circular(12),
      onTap: onTap ?? onEdit,
      onLongPress: onDelete,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: standaloneCard ? 0 : 4,
          vertical: 10,
        ),
        child: Row(
          children: [
            BentoIconBadge(
              icon: leadingIcon,
              backgroundColor: badgeBg,
              iconColor: badgeFg,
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
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: FinanceColors.slateInk(context),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: FinanceColors.muted(context),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '$prefix${formatRupiah(item.amount)}',
              style: monoAmountStyle(context, fontSize: 15, color: typeColor),
            ),
            if (onEdit != null || onDelete != null)
              PopupMenuButton<String>(
                tooltip: 'Aksi transaksi',
                onSelected: (value) {
                  if (value == 'edit') onEdit?.call();
                  if (value == 'delete') onDelete?.call();
                },
                itemBuilder: (_) => [
                  if (onEdit != null)
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined, size: 18),
                          SizedBox(width: 8),
                          Text('Edit'),
                        ],
                      ),
                    ),
                  if (onDelete != null)
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline, size: 18),
                          SizedBox(width: 8),
                          Text('Hapus'),
                        ],
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );

    if (!standaloneCard) return row;

    return Padding(
      key: ValueKey(item.id),
      padding: const EdgeInsets.only(bottom: 10),
      child: BentoGlassBox(
        borderRadius: 16,
        shadowOffset: 2,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        onTap: onTap ?? onEdit,
        onLongPress: onDelete,
        child: row,
      ),
    );
  }
}
