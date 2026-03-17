import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../providers/ai_analysis_provider.dart';

class AnalysisTypeButton extends StatelessWidget {
  final AnalysisType type;
  final VoidCallback onTap;
  const AnalysisTypeButton({super.key, required this.type, required this.onTap});

  IconData get _icon => switch (type) {
    AnalysisType.portfolioHealth      => Icons.health_and_safety_outlined,
    AnalysisType.diversification      => Icons.pie_chart_outline_rounded,
    AnalysisType.riskAssessment       => Icons.shield_outlined,
    AnalysisType.rebalanceSuggestions => Icons.balance_rounded,
  };

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color:        AppColors.bg1,
          borderRadius: BorderRadius.circular(14),
          border:       Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                color:        AppColors.accentDim,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(_icon, color: AppColors.accent, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(type.title.replaceAll(RegExp(r'^.*?  '), ''),
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 3),
                  Text(type.subtitle,
                      style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.textMuted, size: 20),
          ],
        ),
      ),
    );
  }
}
