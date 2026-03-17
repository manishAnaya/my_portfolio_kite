import 'package:flutter/material.dart';
import '../../../core/models/user_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';

class MarginsCard extends StatelessWidget {
  final Margins margins;
  const MarginsCard({super.key, required this.margins});

  @override
  Widget build(BuildContext context) {
    final total      = margins.available + margins.used;
    final usedFrac   = total > 0 ? (margins.used / total).clamp(0.0, 1.0) : 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:        AppColors.bg1,
        borderRadius: BorderRadius.circular(16),
        border:       Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Available Margin',
                  style: Theme.of(context).textTheme.titleMedium),
              const Icon(Icons.account_balance_outlined,
                  color: AppColors.textMuted, size: 18),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _Item(label: 'Available',   value: CurrencyFormatter.whole(margins.available), color: AppColors.profit),
              _Item(label: 'Used',        value: CurrencyFormatter.whole(margins.used),      color: AppColors.loss),
              _Item(label: 'Collateral',  value: CurrencyFormatter.whole(margins.collateral),color: AppColors.warning),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value:      usedFrac,
              minHeight:  4,
              backgroundColor: AppColors.bg3,
              valueColor:      AlwaysStoppedAnimation<Color>(
                usedFrac > 0.8 ? AppColors.loss : AppColors.accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Item extends StatelessWidget {
  final String label;
  final String value;
  final Color  color;
  const _Item({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: Theme.of(context).textTheme.labelLarge),
      const SizedBox(height: 3),
      Text(value,
          style: TextStyle(
            fontWeight: FontWeight.w600, color: color,
          )),
    ],
  );
}
