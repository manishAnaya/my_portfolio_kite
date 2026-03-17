import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/order_model.dart';
import '../../../core/providers/portfolio_providers.dart';
import '../../../core/providers/filter_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_error_widget.dart';
import '../../../core/widgets/app_shimmer.dart';
import '../widgets/order_card.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(ordersProvider);
    final filter      = ref.watch(ordersFilterProvider);

    return Scaffold(
      backgroundColor: AppColors.bg0,
      appBar: AppBar(
        title: ordersAsync.whenOrNull(
          data: (o) => Text('Orders (${o.length})'),
        ) ?? const Text('Orders'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.invalidate(ordersProvider),
          ),
        ],
      ),
      body: ordersAsync.when(
        loading: () => const AppShimmerList(count: 5, itemHeight: 100),
        error:   (e, _) => AppErrorWidget(error: e, fullScreen: true,
            onRetry: () => ref.invalidate(ordersProvider)),
        data:    (orders) {
          final filtered = _applyFilter(orders, filter);
          return Column(
            children: [
              // ── Filter chips ─────────────────────────────────────────────
              _FilterRow(
                current:   filter,
                allOrders: orders,
                onChanged: (f) =>
                    ref.read(ordersFilterProvider.notifier).state = f,
              ),

              // ── Orders list ──────────────────────────────────────────────
              Expanded(
                child: filtered.isEmpty
                    ? _EmptyOrders(filter: filter)
                    : RefreshIndicator(
                        color: AppColors.accent,
                        backgroundColor: AppColors.bg2,
                        onRefresh: () async =>
                            ref.invalidate(ordersProvider),
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                          itemCount:        filtered.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemBuilder: (_, i) =>
                              OrderCard(order: filtered[i]),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<Order> _applyFilter(List<Order> orders, OrdersFilter f) => switch (f) {
    OrdersFilter.all       => orders,
    OrdersFilter.open      => orders.where((o) => o.isOpen).toList(),
    OrdersFilter.complete  => orders.where((o) => o.isComplete).toList(),
    OrdersFilter.cancelled => orders.where((o) => o.isCancelled).toList(),
    OrdersFilter.rejected  => orders.where((o) => o.isRejected).toList(),
  };
}

// ── Filter Chips ──────────────────────────────────────────────────────────────

class _FilterRow extends StatelessWidget {
  final OrdersFilter                current;
  final List<Order>                 allOrders;
  final ValueChanged<OrdersFilter>  onChanged;
  const _FilterRow({
    required this.current,
    required this.allOrders,
    required this.onChanged,
  });

  int _count(OrdersFilter f) => switch (f) {
    OrdersFilter.all       => allOrders.length,
    OrdersFilter.open      => allOrders.where((o) => o.isOpen).length,
    OrdersFilter.complete  => allOrders.where((o) => o.isComplete).length,
    OrdersFilter.cancelled => allOrders.where((o) => o.isCancelled).length,
    OrdersFilter.rejected  => allOrders.where((o) => o.isRejected).length,
  };

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        children: OrdersFilter.values.map((f) {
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

class _EmptyOrders extends StatelessWidget {
  final OrdersFilter filter;
  const _EmptyOrders({required this.filter});

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.receipt_long_outlined,
            size: 48, color: AppColors.textMuted),
        const SizedBox(height: 16),
        Text(
          'No ${filter == OrdersFilter.all ? '' : '${filter.name} '}orders today',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 6),
        const Text(
          'Orders placed today will appear here',
          style: TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
      ],
    ),
  );
}
