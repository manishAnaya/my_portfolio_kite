import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/kite_api_client.dart';
import '../models/holding_model.dart';
import '../models/position_model.dart';
import '../models/order_model.dart';
import '../models/user_model.dart';

// ── User ──────────────────────────────────────────────────────────────────────

final userProfileProvider = FutureProvider<UserProfile>((ref) async {
  final data = await ref.watch(kiteApiClientProvider).getUserProfile();
  return UserProfile.fromJson(data);
});

final marginsProvider = FutureProvider<Margins>((ref) async {
  final data = await ref.watch(kiteApiClientProvider).getMargins();
  return Margins.fromJson(data);
});

// ── Holdings ──────────────────────────────────────────────────────────────────

final holdingsProvider = FutureProvider<List<Holding>>((ref) async {
  final list = await ref.watch(kiteApiClientProvider).getHoldings();
  return list.map((e) => Holding.fromJson(e as Map<String, dynamic>)).toList();
});

/// Derived summary — recomputed whenever holdingsProvider changes
final portfolioSummaryProvider = Provider<AsyncValue<PortfolioSummary>>((ref) {
  return ref.watch(holdingsProvider).whenData((holdings) {
    final invested = holdings.fold(0.0, (s, h) => s + h.investedValue);
    final current  = holdings.fold(0.0, (s, h) => s + h.currentValue);
    final pnl      = current - invested;
    final pnlPct   = invested > 0 ? (pnl / invested) * 100 : 0.0;
    final todayPnl = holdings.fold(0.0, (s, h) => s + h.dayChange * h.quantity);

    return PortfolioSummary(
      totalInvested:    invested,
      totalCurrent:     current,
      totalPnl:         pnl,
      totalPnlPercent:  pnlPct,
      todaysPnl:        todayPnl,
      holdingsCount:    holdings.length,
    );
  });
});

class PortfolioSummary {
  final double totalInvested;
  final double totalCurrent;
  final double totalPnl;
  final double totalPnlPercent;
  final double todaysPnl;
  final int    holdingsCount;

  const PortfolioSummary({
    required this.totalInvested,
    required this.totalCurrent,
    required this.totalPnl,
    required this.totalPnlPercent,
    required this.todaysPnl,
    required this.holdingsCount,
  });
}

// ── Positions ─────────────────────────────────────────────────────────────────

final positionsProvider = FutureProvider<PositionsData>((ref) async {
  final data = await ref.watch(kiteApiClientProvider).getPositions();
  return PositionsData(
    net: (data['net'] as List? ?? [])
        .map((e) => Position.fromJson(e as Map<String, dynamic>))
        .toList(),
    day: (data['day'] as List? ?? [])
        .map((e) => Position.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
});

// ── Orders ────────────────────────────────────────────────────────────────────

final ordersProvider = FutureProvider<List<Order>>((ref) async {
  final list = await ref.watch(kiteApiClientProvider).getOrders();
  return list.map((e) => Order.fromJson(e as Map<String, dynamic>)).toList();
});

// ── Refresh helper ────────────────────────────────────────────────────────────

void refreshAll(WidgetRef ref) {
  ref.invalidate(holdingsProvider);
  ref.invalidate(positionsProvider);
  ref.invalidate(ordersProvider);
  ref.invalidate(marginsProvider);
  ref.invalidate(userProfileProvider);
}
