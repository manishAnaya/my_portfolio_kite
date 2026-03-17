import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/holding_model.dart';
import '../../../core/providers/portfolio_providers.dart';
import '../../../core/providers/filter_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_error_widget.dart';
import '../../../core/widgets/app_shimmer.dart';
import '../widgets/holding_card.dart';
import '../widgets/holdings_summary_bar.dart';

class HoldingsScreen extends ConsumerWidget {
  const HoldingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final holdingsAsync = ref.watch(holdingsProvider);
    final sortBy        = ref.watch(holdingsSortByProvider);

    return Scaffold(
      backgroundColor: AppColors.bg0,
      appBar: AppBar(
        title: holdingsAsync.whenOrNull(
          data: (h) => Text('Holdings (${h.length})'),
        ) ?? const Text('Holdings'),
        actions: [
          _SortButton(current: sortBy,
              onChanged: (v) =>
                  ref.read(holdingsSortByProvider.notifier).state = v),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.invalidate(holdingsProvider),
          ),
        ],
      ),
      body: holdingsAsync.when(
        loading: () => const AppShimmerList(count: 6, itemHeight: 90),
        error:   (e, _) => AppErrorWidget(error: e, fullScreen: true,
            onRetry: () => ref.invalidate(holdingsProvider)),
        data:    (holdings) {
          if (holdings.isEmpty) {
            return const Center(
              child: Text('No holdings found',
                  style: TextStyle(color: AppColors.textMuted)));
          }
          final sorted = _sortHoldings([...holdings], sortBy);
          return RefreshIndicator(
            color: AppColors.accent, backgroundColor: AppColors.bg2,
            onRefresh: () async => ref.invalidate(holdingsProvider),
            child: Column(
              children: [
                HoldingsSummaryBar(holdings: sorted),
                Expanded(
                  child: ListView.separated(
                    padding:          const EdgeInsets.fromLTRB(16, 12, 16, 32),
                    itemCount:        sorted.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder:      (_, i) => HoldingCard(holding: sorted[i]),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  List<Holding> _sortHoldings(List<Holding> list, HoldingsSortBy by) {
    switch (by) {
      case HoldingsSortBy.currentValue: return list..sort((a, b) => b.currentValue.compareTo(a.currentValue));
      case HoldingsSortBy.pnl:          return list..sort((a, b) => b.pnl.compareTo(a.pnl));
      case HoldingsSortBy.pnlPercent:   return list..sort((a, b) => b.pnlPercent.compareTo(a.pnlPercent));
      case HoldingsSortBy.dayChange:    return list..sort((a, b) => b.dayChangePercent.compareTo(a.dayChangePercent));
      case HoldingsSortBy.name:         return list..sort((a, b) => a.tradingsymbol.compareTo(b.tradingsymbol));
    }
  }
}

// ── Sort popup button ─────────────────────────────────────────────────────────

class _SortButton extends StatelessWidget {
  final HoldingsSortBy current;
  final ValueChanged<HoldingsSortBy> onChanged;
  const _SortButton({required this.current, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<HoldingsSortBy>(
      icon:  const Icon(Icons.sort_rounded),
      color: AppColors.bg2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.border),
      ),
      onSelected: onChanged,
      itemBuilder: (_) => [
        _item(HoldingsSortBy.currentValue, 'Current Value'),
        _item(HoldingsSortBy.pnl,          'P&L (₹)'),
        _item(HoldingsSortBy.pnlPercent,   'P&L (%)'),
        _item(HoldingsSortBy.dayChange,    'Day Change'),
        _item(HoldingsSortBy.name,         'Name (A–Z)'),
      ],
    );
  }

  PopupMenuItem<HoldingsSortBy> _item(HoldingsSortBy v, String label) =>
      PopupMenuItem(
        value: v,
        child: Row(
          children: [
            Icon(current == v ? Icons.check : Icons.circle_outlined,
                size: 16,
                color: current == v ? AppColors.accent : AppColors.textMuted),
            const SizedBox(width: 10),
            Text(label,
                style: const TextStyle(
                    color: AppColors.textPrimary, fontSize: 13)),
          ],
        ),
      );
}
