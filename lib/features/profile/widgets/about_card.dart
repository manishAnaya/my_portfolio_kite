import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class AboutCard extends StatelessWidget {
  const AboutCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:        AppColors.bg1,
        borderRadius: BorderRadius.circular(16),
        border:       Border.all(color: AppColors.border),
      ),
      child: const Column(
        children: [
          _Row(icon: Icons.api_rounded,            label: 'API',              value: 'Kite Connect v3 (Personal)'),
          SizedBox(height: 12),
          _Row(icon: Icons.phone_android_rounded,  label: 'App Version',      value: '1.0.0'),
          SizedBox(height: 12),
          _Row(icon: Icons.storage_rounded,        label: 'State Management', value: 'Riverpod 2.x'),
          SizedBox(height: 12),
          _Row(icon: Icons.security_rounded,       label: 'Token Storage',    value: 'Flutter Secure Storage'),
          SizedBox(height: 12),
          _Row(icon: Icons.navigation_rounded,     label: 'Navigation',       value: 'GoRouter'),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final IconData icon;
  final String   label;
  final String   value;
  const _Row({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 16, color: AppColors.textMuted),
      const SizedBox(width: 10),
      Expanded(
        child: Text(label,
            style: Theme.of(context).textTheme.bodyMedium),
      ),
      Text(
        value,
        style: const TextStyle(
                    fontSize:   11,
          color:      AppColors.textMuted,
        ),
      ),
    ],
  );
}
