import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/models/holding_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';

class HoldingsSummaryBar extends StatelessWidget {
  final List<Holding> holdings;
  const HoldingsSummaryBar({super.key, required this.holdings});

  @override
  Widget build(BuildContext context) {
    final invested = holdings.fold(0.0, (s, h) => s + h.investedValue);
    final current  = holdings.fold(0.0, (s, h) => s + h.currentValue);
    final pnl      = current - invested;
    final pnlPct   = invested > 0 ? (pnl / invested) * 100 : 0.0;
    final isProfit = pnl >= 0;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color:        AppColors.bg1,
        borderRadius: BorderRadius.circular(14),
        border:       Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _SummaryItem(label: 'Invested', value: CurrencyFormatter.whole(invested)),
          _SummaryItem(label: 'Current',  value: CurrencyFormatter.whole(current)),
          _SummaryItem(
            label: 'P&L',
            value: '${isProfit ? '+' : ''}${CurrencyFormatter.compact(pnl)}  (${CurrencyFormatter.percent(pnlPct)})',
            color: isProfit ? AppColors.profit : AppColors.loss,
          ),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;
  const _SummaryItem({required this.label, required this.value, this.color});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: Theme.of(context).textTheme.labelLarge),
      const SizedBox(height: 3),
      Text(value,
          style: GoogleFonts.jetBrainsMono(
            fontSize:   12,
            fontWeight: FontWeight.w600,
            color:      color ?? AppColors.textPrimary,
          )),
    ],
  );
}
