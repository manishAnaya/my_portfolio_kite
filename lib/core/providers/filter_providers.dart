import 'package:flutter_riverpod/flutter_riverpod.dart';

// ── Holdings sort ─────────────────────────────────────────────────────────────

enum HoldingsSortBy {
  currentValue,
  pnl,
  pnlPercent,
  dayChange,
  name,
}

final holdingsSortByProvider = StateProvider<HoldingsSortBy>(
  (_) => HoldingsSortBy.currentValue,
);

// ── Positions filter ──────────────────────────────────────────────────────────

enum PositionsFilter { all, long, short }

final positionsFilterProvider = StateProvider<PositionsFilter>(
  (_) => PositionsFilter.all,
);

// ── Orders filter ─────────────────────────────────────────────────────────────

enum OrdersFilter { all, open, complete, cancelled, rejected }

final ordersFilterProvider = StateProvider<OrdersFilter>(
  (_) => OrdersFilter.all,
);
