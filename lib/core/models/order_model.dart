/// Kite Connect /orders response model
class Order {
  final String orderId;
  final String parentOrderId;
  final String exchangeOrderId;
  final String tradingsymbol;
  final String exchange;
  final String transactionType;
  final String orderType;
  final String product;
  final String variety;
  final String status;
  final String statusMessage;
  final int quantity;
  final int pendingQuantity;
  final int filledQuantity;
  final double price;
  final double averagePrice;
  final double triggerPrice;
  final String validity;
  final String orderTimestamp;
  final String exchangeTimestamp;
  final String tag;

  const Order({
    required this.orderId,
    required this.parentOrderId,
    required this.exchangeOrderId,
    required this.tradingsymbol,
    required this.exchange,
    required this.transactionType,
    required this.orderType,
    required this.product,
    required this.variety,
    required this.status,
    required this.statusMessage,
    required this.quantity,
    required this.pendingQuantity,
    required this.filledQuantity,
    required this.price,
    required this.averagePrice,
    required this.triggerPrice,
    required this.validity,
    required this.orderTimestamp,
    required this.exchangeTimestamp,
    required this.tag,
  });

  bool get isBuy => transactionType == 'BUY';
  bool get isComplete => status == 'COMPLETE';
  bool get isRejected => status == 'REJECTED';
  bool get isCancelled => status == 'CANCELLED';
  bool get isOpen => status == 'OPEN' || status == 'TRIGGER PENDING';

  factory Order.fromJson(Map<String, dynamic> j) => Order(
    orderId: j['order_id'] ?? '',
    parentOrderId: j['parent_order_id'] ?? '',
    exchangeOrderId: j['exchange_order_id'] ?? '',
    tradingsymbol: j['tradingsymbol'] ?? '',
    exchange: j['exchange'] ?? '',
    transactionType: j['transaction_type'] ?? '',
    orderType: j['order_type'] ?? '',
    product: j['product'] ?? '',
    variety: j['variety'] ?? '',
    status: j['status'] ?? '',
    statusMessage: j['status_message'] ?? '',
    quantity: (j['quantity'] as int?) ?? 0,
    pendingQuantity: (j['pending_quantity'] as int?) ?? 0,
    filledQuantity: (j['filled_quantity'] as int?) ?? 0,
    price: _d(j['price']),
    averagePrice: _d(j['average_price']),
    triggerPrice: _d(j['trigger_price']),
    validity: j['validity'] ?? '',
    orderTimestamp: j['order_timestamp']?.toString() ?? '',
    exchangeTimestamp: j['exchange_timestamp']?.toString() ?? '',
    tag: j['tag'] ?? '',
  );

  static double _d(dynamic v) => (v ?? 0).toDouble();
}
