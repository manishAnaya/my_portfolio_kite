import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class AiDisclaimer extends StatelessWidget {
  const AiDisclaimer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color:        AppColors.warning.withOpacity(0.07),
        borderRadius: BorderRadius.circular(10),
        border:       Border.all(color: AppColors.warning.withOpacity(0.25)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded,
              color: AppColors.warning, size: 16),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'AI analysis is for informational purposes only and does not '
              'constitute SEBI-registered investment advice. Always consult a '
              'registered investment advisor before making any decisions.',
              style: TextStyle(
                                fontSize:   11,
                color:      AppColors.warning,
                height:     1.55,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
