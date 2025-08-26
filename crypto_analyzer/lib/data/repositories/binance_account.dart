import 'package:dio/dio.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import '../../domain/entities/account.dart';

class BinanceAccountClient {
  final Dio _dio;
  final String apiKey;
  final String secret;
  BinanceAccountClient({required this.apiKey, required this.secret})
      : _dio = Dio(BaseOptions(baseUrl: 'https://api.binance.com', headers: {'X-MBX-APIKEY': apiKey}));

  String _sign(String query) {
    final key = utf8.encode(secret);
    final msg = utf8.encode(query);
    final hmacSha256 = Hmac(sha256, key);
    final digest = hmacSha256.convert(msg);
    return digest.toString();
  }

  Future<AccountSnapshot> getSpotSnapshot() async {
    final ts = DateTime.now().millisecondsSinceEpoch;
    final qs = 'timestamp=$ts&recvWindow=5000';
    final sig = _sign(qs);
    final r = await _dio.get('/api/v3/account', queryParameters: {'timestamp': ts, 'recvWindow': 5000, 'signature': sig});
    final balancesRaw = (r.data['balances'] as List).cast<Map>();
    final nonZero = balancesRaw.where((b) => double.parse(b['free']) + double.parse(b['locked']) > 0).toList();
    // prices for valuation: fetch ticker prices for quoted USDT symbols where possible (limited: just BTC/ETH/BNB/USDT)
    final prices = <String,double>{};
    for (final asset in ['BTC','ETH','BNB','USDT']) {
      if (asset == 'USDT') { prices['USDT'] = 1.0; continue; }
      try {
        final p = await _dio.get('/api/v3/ticker/price', queryParameters: {'symbol': '${asset}USDT'});
        prices[asset] = double.parse(p.data['price']);
      } catch (_) {}
    }
    final balances = <Balance>[];
    for (final b in nonZero) {
      final asset = b['asset'] as String;
      final free = double.parse(b['free']);
      final locked = double.parse(b['locked']);
      final price = prices[asset] ?? 0.0;
      balances.add(Balance(asset: asset, free: free, locked: locked, priceUsd: price));
    }
    // open orders
    final qs2 = 'timestamp=$ts&recvWindow=5000';
    final sig2 = _sign(qs2);
    final r2 = await _dio.get('/api/v3/openOrders', queryParameters: {'timestamp': ts, 'recvWindow': 5000, 'signature': sig2});
    final orders = (r2.data as List).cast<Map>().map((o) => OpenOrder(
      id: o['orderId'].toString(),
      symbol: o['symbol'],
      side: o['side'],
      type: o['type'],
      price: double.tryParse(o['price'] ?? '0') ?? 0.0,
      qty: double.tryParse(o['origQty'] ?? '0') ?? 0.0,
      ts: DateTime.fromMillisecondsSinceEpoch(o['time'] as int, isUtc: true),
    )).toList();

    // futures positions (USDT-M): use fapi positionRisk
    final fdio = Dio(BaseOptions(baseUrl: 'https://fapi.binance.com', headers: {'X-MBX-APIKEY': apiKey}));
    final ts3 = DateTime.now().millisecondsSinceEpoch;
    final qs3 = 'timestamp=$ts3&recvWindow=5000';
    final sig3 = _sign(qs3);
    final r3 = await fdio.get('/fapi/v2/positionRisk', queryParameters: {'timestamp': ts3, 'recvWindow': 5000, 'signature': sig3});
    final positions = <Position>[];
    for (final p in (r3.data as List).cast<Map>()) {
      final amt = double.parse(p['positionAmt']);
      if (amt == 0) continue;
      final entry = double.tryParse(p['entryPrice']) ?? 0.0;
      final upnl = double.tryParse(p['unRealizedProfit']) ?? 0.0;
      positions.add(Position(
        symbol: p['symbol'],
        side: amt > 0 ? 'LONG' : 'SHORT',
        size: amt.abs(),
        entry: entry,
        liqPrice: double.tryParse(p['liquidationPrice'] ?? '0'),
        unrealizedPnl: upnl,
      ));
    }

    return AccountSnapshot(exchange: 'Binance', ts: DateTime.now().toUtc(), balances: balances, openOrders: orders, positions: positions);
  }
}