import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';

/// Compact or expanded P&L badge showing value + percent.
class PnlBadge extends StatelessWidget {
  final double value;
  final double percent;

  /// [compact] = one-liner with arrow icon and percent only.
  /// [compact] = false → boxed badge with ₹ amount + percent.
  final bool compact;

  const PnlBadge({
    super.key,
    required this.value,
    required this.percent,
    this.compact = true,
  });

  @override
  Widget build(BuildContext context) {
    final isProfit = value >= 0;
    final color    = isProfit ? AppColors.profit : AppColors.loss;
    final sign     = isProfit ? '+' : '';

    if (compact) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isProfit ? Icons.arrow_drop_up : Icons.arrow_drop_down,
            color: color, size: 16,
          ),
          Text(
            '$sign${percent.toStringAsFixed(2)}%',
            style: TextStyle(
                            fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color:  color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: color.withOpacity(0.30)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$sign${CurrencyFormatter.compact(value)}',
            style: TextStyle(
                            fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          Text(
            '$sign${percent.toStringAsFixed(2)}%',
            style: TextStyle(
                            fontSize: 10,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
