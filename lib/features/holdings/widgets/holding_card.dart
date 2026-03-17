import 'package:flutter/material.dart';
import '../../../core/models/holding_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../shared/widgets/pnl_badge.dart';
import '../../shared/widgets/stock_avatar.dart';

class HoldingCard extends StatelessWidget {
  final Holding holding;
  const HoldingCard({super.key, required this.holding});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:        AppColors.bg1,
        borderRadius: BorderRadius.circular(14),
        border:       Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          // ── Top row: avatar + symbol + LTP + day change ──────────────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StockAvatar(symbol: holding.tradingsymbol),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      holding.tradingsymbol,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${holding.quantity} qty  ·  ${holding.exchange}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    if (holding.t1Quantity > 0) ...[
                      const SizedBox(height: 2),
                      Text(
                        'T+1: ${holding.t1Quantity} qty pending',
                        style: const TextStyle(
                                                    fontSize:   11,
                          color:      AppColors.warning,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    CurrencyFormatter.full(holding.lastPrice),
                    style: const TextStyle(
                      fontSize:    14,
                      fontWeight:  FontWeight.w600,
                      color:       AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  _DayChangeBadge(
                    change:  holding.dayChange,
                    percent: holding.dayChangePercent,
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),

          // ── Bottom row: avg · invested · current · P&L ───────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _Detail(
                label: 'Avg',
                value: CurrencyFormatter.full(holding.averagePrice),
              ),
              _Detail(
                label: 'Invested',
                value: CurrencyFormatter.whole(holding.investedValue),
              ),
              _Detail(
                label: 'Current',
                value: CurrencyFormatter.whole(holding.currentValue),
              ),
              PnlBadge(
                value:   holding.pnl,
                percent: holding.pnlPercent,
                compact: false,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Internal widgets ──────────────────────────────────────────────────────────

class _DayChangeBadge extends StatelessWidget {
  final double change;
  final double percent;
  const _DayChangeBadge({required this.change, required this.percent});

  @override
  Widget build(BuildContext context) {
    final isUp  = change >= 0;
    final color = isUp ? AppColors.profit : AppColors.loss;
    final sign  = isUp ? '+' : '';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          isUp ? Icons.arrow_drop_up : Icons.arrow_drop_down,
          size: 16, color: color,
        ),
        Text(
          '$sign${percent.toStringAsFixed(2)}%',
          style: TextStyle(
                        fontSize:   11,
            color:      color,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _Detail extends StatelessWidget {
  final String label;
  final String value;
  const _Detail({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: Theme.of(context).textTheme.labelLarge),
      const SizedBox(height: 2),
      Text(
        value,
        style: const TextStyle(
                    fontSize:   11,
          color:      AppColors.textSecondary,
        ),
      ),
    ],
  );
}
