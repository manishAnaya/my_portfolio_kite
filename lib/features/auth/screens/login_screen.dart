import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/api/kite_api_client.dart';
import '../../../core/theme/app_colors.dart';

class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final client = ref.read(kiteApiClientProvider);

    return Scaffold(
      backgroundColor: AppColors.bg0,
      body: Stack(
        children: [
          // Ambient glow top-right
          Positioned(
            top: -120,
            right: -120,
            child: Container(
              width: 400,
              height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.accent.withValues(alpha: 0.08),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          // Ambient glow bottom-left
          Positioned(
            bottom: -80,
            left: -80,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.accent.withValues(alpha: 0.05),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Spacer(flex: 2),

                  // ── App icon ────────────────────────────────────────────
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.accentDim,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.borderAccent),
                    ),
                    child: const Icon(
                      Icons.candlestick_chart_rounded,
                      color: AppColors.accent,
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: 28),

                  // ── Headline ────────────────────────────────────────────
                  Text(
                    'Kite\nPortfolio',
                    style: Theme.of(
                      context,
                    ).textTheme.displayLarge?.copyWith(height: 1.1),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Your personal Zerodha portfolio manager.\nPowered by Kite Connect Personal API.',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.copyWith(height: 1.6),
                  ),

                  const Spacer(flex: 3),

                  // ── Feature pills ───────────────────────────────────────
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: const [
                      _FeaturePill(
                        icon: Icons.pie_chart_outline,
                        label: 'Holdings',
                      ),
                      _FeaturePill(icon: Icons.trending_up, label: 'Positions'),
                      _FeaturePill(
                        icon: Icons.receipt_long_outlined,
                        label: 'Orders',
                      ),
                      _FeaturePill(
                        icon: Icons.account_balance_outlined,
                        label: 'Margins',
                      ),
                      _FeaturePill(
                        icon: Icons.auto_awesome_outlined,
                        label: 'AI Analysis',
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),

                  // ── Login button ────────────────────────────────────────
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final uri = Uri.parse(client.loginUrl);
                        await launchUrl(
                          uri,
                          mode: LaunchMode.externalApplication,
                        );
                      },
                      icon: const Icon(Icons.login_rounded, size: 18),
                      label: const Text('Login with Zerodha'),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Center(
                    child: Text(
                      'Kite Connect Personal API · Free',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ),
                  const Spacer(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturePill extends StatelessWidget {
  final IconData icon;
  final String label;
  const _FeaturePill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.bg2,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.accent),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
