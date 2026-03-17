import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/app_constants.dart';
import '../storage/auth_storage.dart';

final kiteApiClientProvider = Provider<KiteApiClient>((ref) {
  final authStorage = ref.watch(authStorageProvider);
  return KiteApiClient(authStorage: authStorage);
});

/// Low-level HTTP client wrapping all Kite Connect v3 REST endpoints.
/// Handles auth header injection and token invalidation on 403.
class KiteApiClient {
  final AuthStorage _authStorage;
  late final Dio _dio;

  KiteApiClient({required AuthStorage authStorage})
    : _authStorage = authStorage {
    _dio = Dio(
      BaseOptions(
        baseUrl: kKiteBaseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'X-Kite-Version': kKiteApiVersion,
          'Content-Type': 'application/x-www-form-urlencoded',
        },
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _authStorage.getAccessToken();
          if (token != null) {
            options.headers['Authorization'] = 'token $kKiteApiKey:$token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode == 403) {
            await _authStorage.clearSession();
          }
          handler.next(error);
        },
      ),
    );
  }

  // ── Auth ──────────────────────────────────────────────────────────────────

  /// Kite Connect login URL — redirects through GitHub Pages callback page.
  /// Set kKiteRedirectUrl in app_constants.dart to your GitHub Pages URL.
  String get loginUrl =>
      '$kKiteLoginUrl?v=$kKiteApiVersion&api_key=$kKiteApiKey';

  Future<Map<String, dynamic>> generateSession(String requestToken) async {
    final checksum = _sha256('$kKiteApiKey$requestToken$kKiteApiSecret');
    final response = await _dio.post(
      '/session/token',
      data: {
        'api_key': kKiteApiKey,
        'request_token': requestToken,
        'checksum': checksum,
      },
    );
    return _data(response);
  }

  Future<void> invalidateSession() async {
    final token = await _authStorage.getAccessToken();
    if (token != null) {
      await _dio.delete(
        '/session/token',
        data: {'api_key': kKiteApiKey, 'access_token': token},
      );
    }
    await _authStorage.clearSession();
  }

  // ── User ──────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getUserProfile() async =>
      _data(await _dio.get('/user/profile'));

  Future<Map<String, dynamic>> getMargins() async =>
      _data(await _dio.get('/user/margins'));

  // ── Portfolio ─────────────────────────────────────────────────────────────

  Future<List<dynamic>> getHoldings() async =>
      _list(await _dio.get('/portfolio/holdings'));

  Future<Map<String, dynamic>> getPositions() async =>
      _data(await _dio.get('/portfolio/positions'));

  // ── Orders ────────────────────────────────────────────────────────────────

  Future<List<dynamic>> getOrders() async => _list(await _dio.get('/orders'));

  Future<List<dynamic>> getTrades() async => _list(await _dio.get('/trades'));

  Future<List<dynamic>> getOrderTrades(String orderId) async =>
      _list(await _dio.get('/orders/$orderId/trades'));

  Future<Map<String, dynamic>> placeOrder({
    required String variety,
    required String exchange,
    required String tradingsymbol,
    required String transactionType,
    required int quantity,
    required String product,
    required String orderType,
    double? price,
    double? triggerPrice,
    String validity = 'DAY',
    String? tag,
  }) async {
    final response = await _dio.post(
      '/orders/$variety',
      data: {
        'exchange': exchange,
        'tradingsymbol': tradingsymbol,
        'transaction_type': transactionType,
        'quantity': quantity.toString(),
        'product': product,
        'order_type': orderType,
        if (price != null) 'price': price.toString(),
        if (triggerPrice != null) 'trigger_price': triggerPrice.toString(),
        'validity': validity,
        'tag': ?tag,
      },
    );
    return _data(response);
  }

  Future<void> cancelOrder({
    required String variety,
    required String orderId,
  }) async {
    await _dio.delete('/orders/$variety/$orderId');
  }

  // ── GTT ───────────────────────────────────────────────────────────────────

  Future<List<dynamic>> getGTTs() async =>
      _list(await _dio.get('/gtt/triggers'));

  // ── Helpers ───────────────────────────────────────────────────────────────

  String _sha256(String input) {
    final bytes = utf8.encode(input);
    return sha256.convert(bytes).toString();
  }

  Map<String, dynamic> _data(Response response) {
    final body = response.data as Map<String, dynamic>;
    if (body['status'] == 'success')
      return body['data'] as Map<String, dynamic>;
    throw KiteApiException(
      message: body['message'] ?? 'Unknown error',
      errorType: body['error_type'] ?? 'UnknownException',
    );
  }

  List<dynamic> _list(Response response) {
    final body = response.data as Map<String, dynamic>;
    if (body['status'] == 'success') return body['data'] as List<dynamic>;
    throw KiteApiException(
      message: body['message'] ?? 'Unknown error',
      errorType: body['error_type'] ?? 'UnknownException',
    );
  }
}

class KiteApiException implements Exception {
  final String message;
  final String errorType;
  const KiteApiException({required this.message, required this.errorType});

  @override
  String toString() => 'KiteApiException($errorType): $message';
}
