import 'package:flutter/material.dart';
import '../../../core/models/holding_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../shared/widgets/pnl_badge.dart';
import '../../shared/widgets/stock_avatar.dart';

class DashboardHoldingRow extends StatelessWidget {
  final Holding holding;
  const DashboardHoldingRow({super.key, required this.holding});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color:        AppColors.bg1,
        borderRadius: BorderRadius.circular(12),
        border:       Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          StockAvatar(symbol: holding.tradingsymbol),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(holding.tradingsymbol,
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 2),
                Text('${holding.quantity} shares · ${holding.exchange}',
                    style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                CurrencyFormatter.whole(holding.currentValue),
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              PnlBadge(value: holding.pnl, percent: holding.pnlPercent),
            ],
          ),
        ],
      ),
    );
  }
}
