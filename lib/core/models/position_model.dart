/// Kite Connect /portfolio/positions response model
class Position {
  final String tradingsymbol;
  final String exchange;
  final String product;
  final int quantity;
  final int buyQuantity;
  final int sellQuantity;
  final double averagePrice;
  final double lastPrice;
  final double pnl;
  final double unrealisedPnl;
  final double realisedPnl;
  final double buyValue;
  final double sellValue;
  final double value;

  const Position({
    required this.tradingsymbol,
    required this.exchange,
    required this.product,
    required this.quantity,
    required this.buyQuantity,
    required this.sellQuantity,
    required this.averagePrice,
    required this.lastPrice,
    required this.pnl,
    required this.unrealisedPnl,
    required this.realisedPnl,
    required this.buyValue,
    required this.sellValue,
    required this.value,
  });

  bool get isLong => quantity > 0;
  bool get isShort => quantity < 0;
  bool get isProfit => pnl >= 0;

  factory Position.fromJson(Map<String, dynamic> j) => Position(
    tradingsymbol: j['tradingsymbol'] ?? '',
    exchange: j['exchange'] ?? '',
    product: j['product'] ?? '',
    quantity: (j['quantity'] as int?) ?? 0,
    buyQuantity: (j['buy_quantity'] as int?) ?? 0,
    sellQuantity: (j['sell_quantity'] as int?) ?? 0,
    averagePrice: _d(j['average_price']),
    lastPrice: _d(j['last_price']),
    pnl: _d(j['pnl']),
    unrealisedPnl: _d(j['unrealised']),
    realisedPnl: _d(j['realised']),
    buyValue: _d(j['buy_value']),
    sellValue: _d(j['sell_value']),
    value: _d(j['value']),
  );

  static double _d(dynamic v) => (v ?? 0).toDouble();
}

/// Wrapper for net + day positions
class PositionsData {
  final List<Position> net;
  final List<Position> day;
  const PositionsData({required this.net, required this.day});
}
