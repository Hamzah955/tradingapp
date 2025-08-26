class Balance {
  final String asset;
  final double free;
  final double locked;
  final double priceUsd; // price for valuation
  Balance({required this.asset, required this.free, required this.locked, required this.priceUsd});

  double get total => free + locked;
  double get valueUsd => total * priceUsd;
}

class OpenOrder {
  final String id;
  final String symbol;
  final String side; // BUY/SELL
  final String type; // LIMIT/MARKET/...
  final double price;
  final double qty;
  final DateTime ts;
  OpenOrder({required this.id, required this.symbol, required this.side, required this.type, required this.price, required this.qty, required this.ts});
}

class Position { // futures
  final String symbol;
  final String side; // LONG/SHORT
  final double size;
  final double entry;
  final double? liqPrice;
  final double unrealizedPnl;
  Position({required this.symbol, required this.side, required this.size, required this.entry, this.liqPrice, required this.unrealizedPnl});
}

class AccountSnapshot {
  final String exchange; // Binance/KuCoin/...
  final DateTime ts;
  final List<Balance> balances;
  final List<OpenOrder> openOrders;
  final List<Position> positions;
  AccountSnapshot({required this.exchange, required this.ts, required this.balances, required this.openOrders, required this.positions});
}