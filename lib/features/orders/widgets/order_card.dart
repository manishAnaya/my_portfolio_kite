import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/models/order_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';

class OrderCard extends StatelessWidget {
  final Order order;
  const OrderCard({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final isBuy      = order.isBuy;
    final buyColor   = AppColors.profit;
    final sellColor  = AppColors.loss;
    final sideColor  = isBuy ? buyColor : sellColor;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:        AppColors.bg1,
        borderRadius: BorderRadius.circular(14),
        border:       Border.all(color: sideColor.withOpacity(0.20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header row ───────────────────────────────────────────────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _TransactionIcon(isBuy: isBuy),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.tradingsymbol,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${order.exchange}  ·  ${order.product}  ·  ${order.orderType}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              _StatusBadge(order: order),
            ],
          ),

          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),

          // ── Detail row ───────────────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _Detail(
                label: 'Qty',
                value: '${order.filledQuantity}/${order.quantity}',
              ),
              _Detail(
                label: 'Price',
                value: order.price > 0
                    ? CurrencyFormatter.full(order.price)
                    : 'MARKET',
              ),
              _Detail(
                label: 'Avg Fill',
                value: order.averagePrice > 0
                    ? CurrencyFormatter.full(order.averagePrice)
                    : '—',
                highlight: true,
              ),
              _Detail(label: 'Validity', value: order.validity),
            ],
          ),

          // ── Rejection / status message ───────────────────────────────────
          if (order.statusMessage.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width:   double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color:        AppColors.bg3,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                order.statusMessage,
                style: const TextStyle(
                                    fontSize:   11,
                  color:      AppColors.warning,
                  height:     1.4,
                ),
              ),
            ),
          ],

          const SizedBox(height: 10),

          // ── Timestamp ────────────────────────────────────────────────────
          Text(
            _fmt(order.orderTimestamp),
            style: Theme.of(context)
                .textTheme
                .labelSmall
                ?.copyWith(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }

  String _fmt(String ts) {
    if (ts.isEmpty) return '';
    try {
      return DateFormat('dd MMM yyyy  HH:mm:ss').format(DateTime.parse(ts));
    } catch (_) {
      return ts;
    }
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _TransactionIcon extends StatelessWidget {
  final bool isBuy;
  const _TransactionIcon({required this.isBuy});

  @override
  Widget build(BuildContext context) {
    final color = isBuy ? AppColors.profit : AppColors.loss;
    return Container(
      width:  38, height: 38,
      decoration: BoxDecoration(
        color:        color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(10),
        border:       Border.all(color: color.withOpacity(0.30)),
      ),
      child: Icon(
        isBuy ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
        color: color, size: 18,
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final Order order;
  const _StatusBadge({required this.order});

  @override
  Widget build(BuildContext context) {
    final Color color;
    if (order.isComplete) {
      color = AppColors.profit;
    } else if (order.isRejected)  color = AppColors.loss;
    else if (order.isCancelled) color = AppColors.textMuted;
    else                        color = AppColors.warning; // open / trigger pending

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color:        color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
        border:       Border.all(color: color.withOpacity(0.40)),
      ),
      child: Text(
        order.status,
        style: TextStyle(
                    fontSize:   10,
          fontWeight: FontWeight.w600,
          color:      color,
        ),
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  final String label;
  final String value;
  final bool   highlight;
  const _Detail({required this.label, required this.value, this.highlight = false});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: Theme.of(context).textTheme.labelLarge),
      const SizedBox(height: 2),
      Text(
        value,
        style: TextStyle(
                    fontSize:   12,
          fontWeight: FontWeight.w500,
          color: highlight ? AppColors.accent : AppColors.textSecondary,
        ),
      ),
    ],
  );
}
