import 'package:flutter/material.dart';
import '../../../core/models/position_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../shared/widgets/stock_avatar.dart';

class PositionCard extends StatelessWidget {
  final Position position;
  const PositionCard({super.key, required this.position});

  @override
  Widget build(BuildContext context) {
    final isLong   = position.isLong;
    final isProfit = position.isProfit;
    final pnlColor = isProfit ? AppColors.profit : AppColors.loss;
    final sideBorderColor = isLong
        ? AppColors.profit.withOpacity(0.20)
        : AppColors.loss.withOpacity(0.20);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:        AppColors.bg1,
        borderRadius: BorderRadius.circular(14),
        border:       Border.all(color: sideBorderColor),
      ),
      child: Column(
        children: [
          // ── Header ───────────────────────────────────────────────────────
          Row(
            children: [
              StockAvatar(symbol: position.tradingsymbol),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          position.tradingsymbol,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(width: 8),
                        _ProductBadge(product: position.product),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        _DirectionBadge(isLong: isLong),
                        const SizedBox(width: 8),
                        Text(
                          '${position.quantity.abs()} qty  ·  ${position.exchange}',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // P&L column
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${isProfit ? '+' : ''}${CurrencyFormatter.full(position.pnl)}',
                    style: TextStyle(
                                            fontSize:   15,
                      fontWeight: FontWeight.w700,
                      color:      pnlColor,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'LTP  ${CurrencyFormatter.full(position.lastPrice)}',
                    style: const TextStyle(
                                            fontSize:   11,
                      color:      AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),

          // ── Stats row ────────────────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _Stat(label: 'Avg',
                  value: CurrencyFormatter.full(position.averagePrice)),
              _Stat(
                label: 'Unrealised',
                value: CurrencyFormatter.full(position.unrealisedPnl),
                color: position.unrealisedPnl >= 0
                    ? AppColors.profit
                    : AppColors.loss,
              ),
              _Stat(
                label: 'Realised',
                value: CurrencyFormatter.full(position.realisedPnl),
                color: position.realisedPnl >= 0
                    ? AppColors.profit
                    : AppColors.loss,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DirectionBadge extends StatelessWidget {
  final bool isLong;
  const _DirectionBadge({required this.isLong});

  @override
  Widget build(BuildContext context) {
    final color = isLong ? AppColors.profit : AppColors.loss;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color:        color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        isLong ? '▲ LONG' : '▼ SHORT',
        style: TextStyle(
                    fontSize:   10,
          fontWeight: FontWeight.w600,
          color:      color,
        ),
      ),
    );
  }
}

class _ProductBadge extends StatelessWidget {
  final String product;
  const _ProductBadge({required this.product});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(
      color:        AppColors.bg3,
      borderRadius: BorderRadius.circular(4),
    ),
    child: Text(
      product,
      style: const TextStyle(
                fontSize:   10,
        color:      AppColors.textMuted,
      ),
    ),
  );
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;
  const _Stat({required this.label, required this.value, this.color});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: Theme.of(context).textTheme.labelLarge),
      const SizedBox(height: 2),
      Text(
        value,
        style: TextStyle(
                    fontSize:   11,
          fontWeight: FontWeight.w500,
          color:      color ?? AppColors.textSecondary,
        ),
      ),
    ],
  );
}
