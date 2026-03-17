import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/position_model.dart';
import '../../../core/providers/portfolio_providers.dart';
import '../../../core/providers/filter_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/app_error_widget.dart';
import '../../../core/widgets/app_shimmer.dart';
import '../widgets/position_card.dart';

class PositionsScreen extends ConsumerWidget {
  const PositionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final positionsAsync = ref.watch(positionsProvider);
    final filter         = ref.watch(positionsFilterProvider);

    return Scaffold(
      backgroundColor: AppColors.bg0,
      appBar: AppBar(
        title: const Text('Positions'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.invalidate(positionsProvider),
          ),
        ],
      ),
      body: positionsAsync.when(
        loading: () => const AppShimmerList(count: 4, itemHeight: 104),
        error:   (e, _) => AppErrorWidget(error: e, fullScreen: true,
            onRetry: () => ref.invalidate(positionsProvider)),
        data:    (positions) {
          final filtered = _applyFilter(positions.net, filter);
          final dayPnl   = positions.day.fold(0.0, (s, p) => s + p.pnl);
          final netPnl   = positions.net.fold(0.0, (s, p) => s + p.pnl);

          return Column(
            children: [
              // ── P&L summary bar ──────────────────────────────────────────
              _PnlSummaryBar(dayPnl: dayPnl, netPnl: netPnl),

              // ── Filter chips ─────────────────────────────────────────────
              _FilterRow(
                current:   filter,
                net:       positions.net,
                onChanged: (f) =>
                    ref.read(positionsFilterProvider.notifier).state = f,
              ),

              // ── List ─────────────────────────────────────────────────────
              Expanded(
                child: filtered.isEmpty
                    ? _EmptyPositions(filter: filter)
                    : RefreshIndicator(
                        color: AppColors.accent,
                        backgroundColor: AppColors.bg2,
                        onRefresh: () async =>
                            ref.invalidate(positionsProvider),
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                          itemCount:        filtered.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemBuilder: (_, i) =>
                              PositionCard(position: filtered[i]),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<Position> _applyFilter(List<Position> list, PositionsFilter f) {
    switch (f) {
      case PositionsFilter.all:   return list;
      case PositionsFilter.long:  return list.where((p) => p.quantity > 0).toList();
      case PositionsFilter.short: return list.where((p) => p.quantity < 0).toList();
    }
  }
}

// ── P&L Summary Bar ───────────────────────────────────────────────────────────

class _PnlSummaryBar extends StatelessWidget {
  final double dayPnl;
  final double netPnl;
  const _PnlSummaryBar({required this.dayPnl, required this.netPnl});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin:  const EdgeInsets.fromLTRB(16, 8, 16, 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color:        AppColors.bg1,
        borderRadius: BorderRadius.circular(14),
        border:       Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(child: _PnlItem(label: 'Day P&L', value: dayPnl)),
          Container(width: 1, height: 36, color: AppColors.border),
          Expanded(child: _PnlItem(label: 'Net P&L', value: netPnl)),
        ],
      ),
    );
  }
}

class _PnlItem extends StatelessWidget {
  final String label;
  final double value;
  const _PnlItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final color = value >= 0 ? AppColors.profit : AppColors.loss;
    return Column(
      children: [
        Text(label, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 4),
        Text(
          '${value >= 0 ? '+' : ''}${CurrencyFormatter.full(value)}',
          style: TextStyle(
                        fontSize:   15,
            fontWeight: FontWeight.w700,
            color:      color,
          ),
        ),
      ],
    );
  }
}

// ── Filter Chips Row ──────────────────────────────────────────────────────────

class _FilterRow extends StatelessWidget {
  final PositionsFilter        current;
  final List<Position>         net;
  final ValueChanged<PositionsFilter> onChanged;
  const _FilterRow({
    required this.current,
    required this.net,
    required this.onChanged,
  });

  int _count(PositionsFilter f) => switch (f) {
    PositionsFilter.all   => net.length,
    PositionsFilter.long  => net.where((p) => p.quantity > 0).length,
    PositionsFilter.short => net.where((p) => p.quantity < 0).length,
  };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Row(
        children: PositionsFilter.values.map((f) {
          final label      = f.name[0].toUpperCase() + f.name.substring(1);
          final isSelected = f == current;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label:    Text('$label (${_count(f)})'),
              selected: isSelected,
              onSelected: (_) => onChanged(f),
              selectedColor: AppColors.accentDim,
              labelStyle: TextStyle(
                                fontSize:   12,
                color:  isSelected ? AppColors.accent : AppColors.textSecondary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
              side: BorderSide(
                color: isSelected ? AppColors.accent : AppColors.border,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ── Empty State ───────────────────────────────────────────────────────────────

class _EmptyPositions extends StatelessWidget {
  final PositionsFilter filter;
  const _EmptyPositions({required this.filter});

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.trending_flat_rounded,
            size: 48, color: AppColors.textMuted),
        const SizedBox(height: 16),
        Text(
          filter == PositionsFilter.all
              ? 'No open positions today'
              : 'No ${filter.name} positions',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 6),
        const Text(
          'Positions taken today appear here',
          style: TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
      ],
    ),
  );
}
