/// Kite Connect /portfolio/holdings response model
class Holding {
  final String tradingsymbol;
  final String exchange;
  final String isin;
  final int quantity;
  final int t1Quantity;
  final int realisedQuantity;
  final double averagePrice;
  final double lastPrice;
  final double pnl;
  final double pnlPercent;
  final double dayChange;
  final double dayChangePercent;
  final double currentValue;
  final double investedValue;

  const Holding({
    required this.tradingsymbol,
    required this.exchange,
    required this.isin,
    required this.quantity,
    required this.t1Quantity,
    required this.realisedQuantity,
    required this.averagePrice,
    required this.lastPrice,
    required this.pnl,
    required this.pnlPercent,
    required this.dayChange,
    required this.dayChangePercent,
    required this.currentValue,
    required this.investedValue,
  });

  bool get isProfit => pnl >= 0;
  bool get isDayProfit => dayChange >= 0;

  factory Holding.fromJson(Map<String, dynamic> j) {
    final qty = (j['quantity'] as int?) ?? 0;
    final avgPrice = _d(j['average_price']);
    final lastPrice = _d(j['last_price']);
    final invested = qty * avgPrice;
    final current = qty * lastPrice;
    final pnl = current - invested;
    final pnlPct = invested > 0 ? (pnl / invested) * 100 : 0.0;

    return Holding(
      tradingsymbol: j['tradingsymbol'] ?? '',
      exchange: j['exchange'] ?? '',
      isin: j['isin'] ?? '',
      quantity: qty,
      t1Quantity: (j['t1_quantity'] as int?) ?? 0,
      realisedQuantity: (j['realised_quantity'] as int?) ?? 0,
      averagePrice: avgPrice,
      lastPrice: lastPrice,
      pnl: pnl,
      pnlPercent: pnlPct,
      dayChange: _d(j['day_change']),
      dayChangePercent: _d(j['day_change_percentage']),
      currentValue: current,
      investedValue: invested,
    );
  }

  static double _d(dynamic v) => (v ?? 0).toDouble();
}
