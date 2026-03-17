/// Kite Connect /user/profile response model
class UserProfile {
  final String userId;
  final String userName;
  final String userShortName;
  final String email;
  final String phone;
  final String broker;
  final List<String> exchanges;
  final List<String> products;
  final List<String> orderTypes;

  const UserProfile({
    required this.userId,
    required this.userName,
    required this.userShortName,
    required this.email,
    required this.phone,
    required this.broker,
    required this.exchanges,
    required this.products,
    required this.orderTypes,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    userId: json['user_id'] ?? '',
    userName: json['user_name'] ?? '',
    userShortName: json['user_shortname'] ?? '',
    email: json['email'] ?? '',
    phone: json['phone'] ?? '',
    broker: json['broker'] ?? '',
    exchanges: List<String>.from(json['exchanges'] ?? []),
    products: List<String>.from(json['products'] ?? []),
    orderTypes: List<String>.from(json['order_types'] ?? []),
  );
}

/// Kite Connect /user/margins equity segment
class Margins {
  final double available;
  final double used;
  final double net;
  final double collateral;

  const Margins({
    required this.available,
    required this.used,
    required this.net,
    required this.collateral,
  });

  factory Margins.fromJson(Map<String, dynamic> json) {
    final equity = (json['equity'] ?? json) as Map<String, dynamic>;
    final netMap = equity['net'] as Map<String, dynamic>? ?? {};
    final utilisedMap = equity['utilised'] as Map<String, dynamic>? ?? {};
    final avail = netMap['available'] as Map<String, dynamic>? ?? {};

    return Margins(
      available: _d(avail['cash']),
      used: _d(utilisedMap['debits']),
      net: _d(netMap['net']),
      collateral: _d(avail['collateral']),
    );
  }

  static double _d(dynamic v) => (v ?? 0).toDouble();
}
