import 'package:material_ui/material_ui.dart';

import '../utils/finance_ui.dart';
import '../utils/formatters.dart';
import 'bento_surface.dart';

class SummaryCard extends StatelessWidget {
  const SummaryCard({
    super.key,
    required this.label,
    required this.amount,
    required this.color,
    required this.icon,
    this.tint = BentoTint.neutral,
    this.labelColor,
    this.onTap,
  });

  final String label;
  final double amount;
  final Color color;
  final IconData icon;
  final BentoTint tint;
  final Color? labelColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final resolvedLabelColor = labelColor ?? FinanceColors.muted(context);

    return BentoGlassBox(
      tint: tint,
      borderRadius: 16,
      padding: const EdgeInsets.all(12),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: resolvedLabelColor,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Icon(icon, size: 16, color: resolvedLabelColor),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatRupiah(amount),
              style: monoAmountStyle(context, fontSize: 15, color: color),
            ),
          ),
        ],
      ),
    );
  }
}
