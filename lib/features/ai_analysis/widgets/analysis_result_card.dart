import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../providers/ai_analysis_provider.dart';

class AnalysisResultCard extends StatelessWidget {
  final AnalysisType type;
  final String       result;
  const AnalysisResultCard({super.key, required this.type, required this.result});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color:        AppColors.bg1,
        borderRadius: BorderRadius.circular(16),
        border:       Border.all(color: AppColors.borderAccent),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Text(
            type.title,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: AppColors.accent,
            ),
          ),
          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 16),

          // Result text (selectable so user can copy insights)
          SelectableText(
            result,
            style: const TextStyle(
                            fontSize:   13.5,
              color:      AppColors.textSecondary,
              height:     1.7,
            ),
          ),
        ],
      ),
    );
  }
}
