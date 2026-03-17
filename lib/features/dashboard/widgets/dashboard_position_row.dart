import 'package:flutter/material.dart';
import '../../../core/models/position_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../shared/widgets/stock_avatar.dart';

class DashboardPositionRow extends StatelessWidget {
  final Position position;
  const DashboardPositionRow({super.key, required this.position});

  @override
  Widget build(BuildContext context) {
    final isLong   = position.isLong;
    final isProfit = position.isProfit;
    final pnlColor = isProfit ? AppColors.profit : AppColors.loss;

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
          StockAvatar(symbol: position.tradingsymbol),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(position.tradingsymbol,
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _DirectionChip(isLong: isLong),
                    const SizedBox(width: 6),
                    Text(
                      '${position.quantity.abs()} · ${position.product}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${isProfit ? '+' : ''}${CurrencyFormatter.full(position.pnl)}',
                style: TextStyle(
                  fontWeight: FontWeight.w700, color: pnlColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'LTP ${CurrencyFormatter.full(position.lastPrice)}',
                style: const TextStyle(
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DirectionChip extends StatelessWidget {
  final bool isLong;
  const _DirectionChip({required this.isLong});

  @override
  Widget build(BuildContext context) {
    final color = isLong ? AppColors.profit : AppColors.loss;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color:        color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        isLong ? '▲ LONG' : '▼ SHORT',
        style: TextStyle(
          fontWeight: FontWeight.w600, color: color,
        ),
      ),
    );
  }
}
