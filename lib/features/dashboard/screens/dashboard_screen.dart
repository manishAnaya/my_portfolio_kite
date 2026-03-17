import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/portfolio_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_error_widget.dart';
import '../../../core/widgets/app_shimmer.dart';
import '../../shared/widgets/section_header.dart';
import '../widgets/portfolio_value_card.dart';
import '../widgets/margins_card.dart';
import '../widgets/dashboard_holding_row.dart';
import '../widgets/dashboard_position_row.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync   = ref.watch(portfolioSummaryProvider);
    final marginsAsync   = ref.watch(marginsProvider);
    final holdingsAsync  = ref.watch(holdingsProvider);
    final positionsAsync = ref.watch(positionsProvider);

    return Scaffold(
      backgroundColor: AppColors.bg0,
      appBar: AppBar(
        title: const Text('Portfolio'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => refreshAll(ref),
          ),
        ],
      ),
      body: RefreshIndicator(
        color:           AppColors.accent,
        backgroundColor: AppColors.bg2,
        onRefresh:       () async => refreshAll(ref),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            // ── Portfolio value ────────────────────────────────────────────
            summaryAsync.when(
              loading: () => const AppShimmer(height: 168),
              error:   (e, _) => AppErrorWidget(error: e, onRetry: () => ref.invalidate(holdingsProvider)),
              data:    (s) => PortfolioValueCard(summary: s),
            ),
            const SizedBox(height: 14),

            // ── Available margins ──────────────────────────────────────────
            marginsAsync.when(
              loading: () => const AppShimmer(height: 100),
              error:   (e, _) => AppErrorWidget(error: e),
              data:    (m) => MarginsCard(margins: m),
            ),
            const SizedBox(height: 28),

            // ── Top Holdings ───────────────────────────────────────────────
            SectionHeader(title: 'Top Holdings', route: '/holdings'),
            const SizedBox(height: 12),
            holdingsAsync.when(
              loading: () => Column(children: List.generate(3,
                (_) => Padding(padding: const EdgeInsets.only(bottom: 8),
                    child: AppShimmer(height: 74)))),
              error:   (e, _) => AppErrorWidget(error: e),
              data:    (list) {
                if (list.isEmpty) return const _EmptyCard(label: 'No holdings');
                final top = [...list]
                  ..sort((a, b) => b.currentValue.compareTo(a.currentValue));
                return Column(
                  children: top.take(5)
                      .map((h) => DashboardHoldingRow(holding: h))
                      .toList(),
                );
              },
            ),
            const SizedBox(height: 28),

            // ── Open Positions ─────────────────────────────────────────────
            SectionHeader(title: 'Open Positions', route: '/positions'),
            const SizedBox(height: 12),
            positionsAsync.when(
              loading: () => Column(children: List.generate(2,
                (_) => Padding(padding: const EdgeInsets.only(bottom: 8),
                    child: AppShimmer(height: 74)))),
              error:   (e, _) => AppErrorWidget(error: e),
              data:    (pos) {
                final open = pos.net.where((p) => p.quantity != 0).toList();
                if (open.isEmpty) return const _EmptyCard(label: 'No open positions');
                return Column(
                  children: open.take(4)
                      .map((p) => DashboardPositionRow(position: p))
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  final String label;
  const _EmptyCard({required this.label});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color:        AppColors.bg1,
      borderRadius: BorderRadius.circular(12),
      border:       Border.all(color: AppColors.border),
    ),
    child: Center(
      child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
    ),
  );
}
