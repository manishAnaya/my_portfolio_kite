import 'package:flutter/material.dart';
import '../../../core/models/user_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';

class MarginsDetailCard extends StatelessWidget {
  final Margins margins;
  const MarginsDetailCard({super.key, required this.margins});

  @override
  Widget build(BuildContext context) {
    final total    = margins.available + margins.used;
    final usedFrac = total > 0 ? (margins.used / total).clamp(0.0, 1.0) : 0.0;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color:        AppColors.bg1,
        borderRadius: BorderRadius.circular(16),
        border:       Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _MarginRow(
            icon:  Icons.account_balance_wallet_outlined,
            label: 'Available Cash',
            value: CurrencyFormatter.full(margins.available),
            color: AppColors.profit,
          ),
          const SizedBox(height: 14),
          _MarginRow(
            icon:  Icons.lock_outline_rounded,
            label: 'Used Margin',
            value: CurrencyFormatter.full(margins.used),
            color: AppColors.loss,
          ),
          const SizedBox(height: 14),
          _MarginRow(
            icon:  Icons.shield_outlined,
            label: 'Collateral',
            value: CurrencyFormatter.full(margins.collateral),
            color: AppColors.warning,
          ),
          const SizedBox(height: 14),
          _MarginRow(
            icon:  Icons.stacked_bar_chart_rounded,
            label: 'Net Worth',
            value: CurrencyFormatter.full(margins.net),
            color: AppColors.accent,
          ),
          const SizedBox(height: 16),

          // Utilisation bar
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Margin Utilisation',
                      style: TextStyle(
                                                    fontSize:   12,
                          color:      AppColors.textMuted)),
                  Text(
                    '${(usedFrac * 100).toStringAsFixed(1)}%',
                    style: const TextStyle(
                                            fontSize:   12,
                      color:      AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value:      usedFrac,
                  minHeight:  8,
                  backgroundColor: AppColors.bg3,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    usedFrac > 0.8 ? AppColors.loss : AppColors.accent,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MarginRow extends StatelessWidget {
  final IconData icon;
  final String   label;
  final String   value;
  final Color    color;
  const _MarginRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 34, height: 34,
        decoration: BoxDecoration(
          color:        color.withOpacity(0.10),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 16, color: color),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Text(label,
            style: Theme.of(context).textTheme.bodyMedium),
      ),
      Text(
        value,
        style: TextStyle(
                    fontSize:   13,
          fontWeight: FontWeight.w600,
          color:      color,
        ),
      ),
    ],
  );
}
