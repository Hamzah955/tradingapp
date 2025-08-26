import 'package:dio/dio.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import '../../domain/entities/account.dart';

class KuCoinAccountClient {
  final Dio _dio;
  final String apiKey;
  final String secret;
  final String passphrase;
  KuCoinAccountClient({required this.apiKey, required this.secret, required this.passphrase})
      : _dio = Dio(BaseOptions(baseUrl: 'https://api.kucoin.com'));

  String _sign(String ts, String method, String endpoint, String query, String body) {
    final str = ts + method + endpoint + query + body;
    final key = utf8.encode(secret);
    final msg = utf8.encode(str);
    final hmacSha256 = Hmac(sha256, key);
    final digest = hmacSha256.convert(msg);
    return base64Encode(digest.bytes);
  }

  String _signPassphrase() {
    final key = utf8.encode(secret);
    final msg = utf8.encode(passphrase);
    final hmacSha256 = Hmac(sha256, key);
    final digest = hmacSha256.convert(msg);
    return base64Encode(digest.bytes);
  }

  Future<AccountSnapshot> getSpotSnapshot() async {
    final ts = DateTime.now().millisecondsSinceEpoch.toString();
    final endpoint = '/api/v1/accounts';
    final sign = _sign(ts, 'GET', endpoint, '', '');
    final headers = {
      'KC-API-KEY': apiKey,
      'KC-API-SIGN': sign,
      'KC-API-TIMESTAMP': ts,
      'KC-API-PASSPHRASE': _signPassphrase(),
      'KC-API-KEY-VERSION': '2',
    };
    final r = await _dio.get(endpoint, options: Options(headers: headers));
    final balancesRaw = (r.data['data'] as List).cast<Map>();
    final nonZero = balancesRaw.where((b) => double.parse(b['balance']) > 0).toList();
    // price fetch via public ticker for few majors only
    final prices = <String,double>{'USDT':1.0};
    for (final asset in ['BTC','ETH','BNB']) {
      try {
        final pr = await _dio.get('/api/v1/market/orderbook/level1', queryParameters: {'symbol': '$asset-USDT'});
        prices[asset] = double.tryParse(pr.data['data']['price'] ?? '0') ?? 0.0;
      } catch (_) {}
    }
    final balances = <Balance>[];
    for (final b in nonZero) {
      final ccy = b['currency'] as String;
      final amt = double.parse(b['balance']);
      final price = prices[ccy] ?? 0.0;
      balances.add(Balance(asset: ccy, free: amt, locked: 0.0, priceUsd: price));
    }
    // open orders (active)
    final endpoint2 = '/api/v1/orders';
    final q = '?status=active';
    final sign2 = _sign(ts, 'GET', endpoint2, q, '');
    final r2 = await _dio.get(endpoint2 + q, options: Options(headers: headers));
    final orders = (r2.data['items'] as List?)?.cast<Map>().map((o) => OpenOrder(
      id: (o['id'] ?? '').toString(),
      symbol: (o['symbol'] ?? ''),
      side: (o['side'] ?? ''),
      type: (o['type'] ?? ''),
      price: double.tryParse(o['price'] ?? '0') ?? 0.0,
      qty: double.tryParse(o['size'] ?? '0') ?? 0.0,
      ts: DateTime.fromMillisecondsSinceEpoch(int.tryParse(ts) ?? 0, isUtc: true),
    )).toList() ?? <OpenOrder>[];

    return AccountSnapshot(exchange: 'KuCoin', ts: DateTime.now().toUtc(), balances: balances, openOrders: orders, positions: const []);
  }
}