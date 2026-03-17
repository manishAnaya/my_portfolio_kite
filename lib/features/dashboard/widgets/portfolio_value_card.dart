import 'package:flutter/material.dart';
import '../../../core/providers/portfolio_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';

class PortfolioValueCard extends StatelessWidget {
  final PortfolioSummary summary;
  const PortfolioValueCard({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final isProfit = summary.totalPnl >= 0;
    final isTodayProfit = summary.todaysPnl >= 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end:   Alignment.bottomRight,
          colors: [AppColors.bg2, AppColors.bg1],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ────────────────────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Portfolio Value',
                  style: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(letterSpacing: 0.8)),
              _Pill(label: '${summary.holdingsCount} stocks'),
            ],
          ),
          const SizedBox(height: 8),

          // ── Current value ─────────────────────────────────────────────────
          Text(
            CurrencyFormatter.full(summary.totalCurrent),
            style: const TextStyle(
                            fontSize: 26,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 16),

          // ── Metrics row ───────────────────────────────────────────────────
          Row(
            children: [
              _Metric(
                label: 'Invested',
                value: CurrencyFormatter.whole(summary.totalInvested),
              ),
              const SizedBox(width: 24),
              _Metric(
                label: 'P&L',
                value: CurrencyFormatter.signed(summary.totalPnl),
                color: isProfit ? AppColors.profit : AppColors.loss,
              ),
              const SizedBox(width: 24),
              _Metric(
                label: 'Returns',
                value: CurrencyFormatter.percent(summary.totalPnlPercent),
                color: isProfit ? AppColors.profit : AppColors.loss,
              ),
            ],
          ),
          const SizedBox(height: 12),

          // ── Today P&L ─────────────────────────────────────────────────────
          Row(
            children: [
              Icon(
                isTodayProfit
                    ? Icons.arrow_upward_rounded
                    : Icons.arrow_downward_rounded,
                size:  14,
                color: isTodayProfit ? AppColors.profit : AppColors.loss,
              ),
              const SizedBox(width: 4),
              Text(
                'Today ${CurrencyFormatter.signed(summary.todaysPnl)}',
                style: TextStyle(
                                    fontSize: 12,
                  color: isTodayProfit ? AppColors.profit : AppColors.loss,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;
  const _Metric({required this.label, required this.value, this.color});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: Theme.of(context).textTheme.labelLarge),
      const SizedBox(height: 2),
      Text(value,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: color ?? AppColors.textPrimary,
          )),
    ],
  );
}

class _Pill extends StatelessWidget {
  final String label;
  const _Pill({required this.label});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: AppColors.accentDim,
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(label,
        style: const TextStyle(
          fontWeight: FontWeight.w500, color: AppColors.accent,
        )),
  );
}
