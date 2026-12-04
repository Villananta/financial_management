import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../utils/finance_ui.dart';
import '../utils/formatters.dart';
import 'bento_surface.dart';

class WalletCard extends StatelessWidget {
  const WalletCard({
    super.key,
    required this.wallet,
    this.onTap,
    this.width,
    this.isWide = false,
  });

  final WalletBalance wallet;
  final VoidCallback? onTap;
  final double? width;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final badgeBg = walletTypeBg(context, wallet.type);
    final badgeFg = walletTypeFg(context, wallet.type);
    final ink = FinanceColors.slateInk(context);

    final box = BentoGlassBox(
      borderRadius: 16,
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: isWide
          ? Row(
              children: [
                BentoIconBadge(
                  icon: walletTypeIcon(wallet.type),
                  backgroundColor: badgeBg,
                  iconColor: badgeFg,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        wallet.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: ink,
                        ),
                      ),
                      Text(
                        walletTypeLabel(wallet.type),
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
                  formatRupiah(wallet.currentBalance),
                  style: monoAmountStyle(context, fontSize: 15, color: ink),
                ),
                const SizedBox(width: 4),
                Icon(Icons.chevron_right, size: 18, color: ink),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    BentoIconBadge(
                      icon: walletTypeIcon(wallet.type),
                      backgroundColor: badgeBg,
                      iconColor: badgeFg,
                    ),
                    Icon(Icons.chevron_right, size: 18, color: ink),
                  ],
                ),
                const SizedBox(height: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      wallet.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        formatRupiah(wallet.currentBalance),
                        style: monoAmountStyle(context, fontSize: 15, color: ink),
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );

    if (width != null) {
      return SizedBox(width: width, child: box);
    }
    return box;
  }
}
