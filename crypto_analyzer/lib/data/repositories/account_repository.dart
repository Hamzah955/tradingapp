import '../../domain/entities/account.dart';

abstract class IAccountRepository {
  Future<AccountSnapshot> getSnapshot();
}

class MockAccountRepository implements IAccountRepository {
  @override
  Future<AccountSnapshot> getSnapshot() async {
    final now = DateTime.now().toUtc();
    final prices = {'BTC': 65000.0, 'ETH': 3000.0, 'USDT': 1.0, 'BNB': 600.0};
    final balances = [
      Balance(asset: 'BTC', free: 0.12, locked: 0.0, priceUsd: prices['BTC']!),
      Balance(asset: 'ETH', free: 1.8, locked: 0.0, priceUsd: prices['ETH']!),
      Balance(asset: 'USDT', free: 2400, locked: 0.0, priceUsd: prices['USDT']!),
      Balance(asset: 'BNB', free: 3.2, locked: 0.0, priceUsd: prices['BNB']!),
    ];
    final openOrders = [
      OpenOrder(id: '1', symbol: 'BTCUSDT', side: 'BUY', type: 'LIMIT', price: 64000, qty: 0.05, ts: now),
      OpenOrder(id: '2', symbol: 'ETHUSDT', side: 'SELL', type: 'LIMIT', price: 3100, qty: 0.4, ts: now),
    ];
    final positions = [
      Position(symbol: 'BTCUSDT', side: 'LONG', size: 0.03, entry: 63500, liqPrice: 48000, unrealizedPnl: 450.0),
    ];
    return AccountSnapshot(exchange: 'Binance (Mock)', ts: now, balances: balances, openOrders: openOrders, positions: positions);
  }
}