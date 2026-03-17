import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/portfolio_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_error_widget.dart';
import '../providers/ai_analysis_provider.dart';
import '../widgets/ai_banner.dart';
import '../widgets/analysis_type_button.dart';
import '../widgets/analysis_result_card.dart';
import '../widgets/ai_disclaimer.dart';

class AiAnalysisScreen extends ConsumerWidget {
  const AiAnalysisScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final aiState      = ref.watch(aiAnalysisProvider);
    final holdingsAsync = ref.watch(holdingsProvider);
    final summaryAsync  = ref.watch(portfolioSummaryProvider);

    return Scaffold(
      backgroundColor: AppColors.bg0,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 28, height: 28,
              decoration: BoxDecoration(
                color:        AppColors.accentDim,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.auto_awesome,
                  color: AppColors.accent, size: 16),
            ),
            const SizedBox(width: 10),
            const Text('AI Analysis'),
          ],
        ),
        actions: [
          if (aiState.result != null || aiState.error != null)
            IconButton(
              icon:     const Icon(Icons.arrow_back_rounded),
              tooltip:  'Back to menu',
              onPressed: () =>
                  ref.read(aiAnalysisProvider.notifier).reset(),
            ),
        ],
      ),
      body: holdingsAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.accent),
        ),
        error: (e, _) => AppErrorWidget(error: e, fullScreen: true),
        data:  (holdings) => summaryAsync.when(
          loading: () => const SizedBox.shrink(),
          error:   (e, _) => AppErrorWidget(error: e, fullScreen: true),
          data:    (summary) {
            // ── Show result ──────────────────────────────────────────────
            if (aiState.result != null) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    AnalysisResultCard(
                        type: aiState.type!, result: aiState.result!),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            ref.read(aiAnalysisProvider.notifier).reset(),
                        icon:  const Icon(Icons.refresh_rounded, size: 16),
                        label: const Text('Run Another Analysis'),
                      ),
                    ),
                  ],
                ),
              );
            }

            // ── Show error ───────────────────────────────────────────────
            if (aiState.error != null) {
              return Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    AppErrorWidget(error: aiState.error!),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: () =>
                          ref.read(aiAnalysisProvider.notifier).reset(),
                      icon:  const Icon(Icons.arrow_back_rounded, size: 16),
                      label: const Text('Back'),
                    ),
                  ],
                ),
              );
            }

            // ── Show loading ─────────────────────────────────────────────
            if (aiState.isLoading) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(
                        color: AppColors.accent, strokeWidth: 2),
                    const SizedBox(height: 24),
                    Text(
                      aiState.type?.loadingMessage ?? 'Analysing…',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Claude is reviewing your portfolio…',
                      style: TextStyle(
                          color: AppColors.textMuted, fontSize: 12),
                    ),
                  ],
                ),
              );
            }

            // ── Show menu ────────────────────────────────────────────────
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AiBanner(holdingsCount: summary.holdingsCount),
                  const SizedBox(height: 24),
                  Text('Choose Analysis',
                      style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 14),
                  ...AnalysisType.values.map((type) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: AnalysisTypeButton(
                      type:  type,
                      onTap: () =>
                          ref.read(aiAnalysisProvider.notifier).analyse(
                                type:     type,
                                holdings: holdings,
                                summary:  summary,
                              ),
                    ),
                  )),
                  const SizedBox(height: 8),
                  const AiDisclaimer(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
