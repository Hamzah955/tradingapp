import '../../domain/entities/account.dart';
import '../../core/secure/secure_store.dart';
import 'binance_account.dart';
import 'kucoin_account.dart';

abstract class IAccountRepository {
  Future<AccountSnapshot> getSnapshot();
}

class MultiAccountRepository implements IAccountRepository {
  @override
  Future<AccountSnapshot> getSnapshot() async {
    final (bk, bs) = await SecureStore.loadBinance();
    final (kk, ks, kp) = await SecureStore.loadKuCoin();
    final snaps = <AccountSnapshot>[];
    if ((bk?.isNotEmpty ?? false) && (bs?.isNotEmpty ?? false)) {
      try { snaps.add(await BinanceAccountClient(apiKey: bk!, secret: bs!).getSpotSnapshot()); } catch (_) {}
    }
    if ((kk?.isNotEmpty ?? false) && (ks?.isNotEmpty ?? false) && (kp?.isNotEmpty ?? false)) {
      try { snaps.add(await KuCoinAccountClient(apiKey: kk!, secret: ks!, passphrase: kp!).getSpotSnapshot()); } catch (_) {}
    }
    if (snaps.isEmpty) {
      // return empty snapshot
      return AccountSnapshot(exchange: 'No Keys', ts: DateTime.now().toUtc(), balances: const [], openOrders: const [], positions: const []);
    }
    // merge
    final balances = <Balance>[]; final orders = <OpenOrder>[]; final positions = <Position>[];
    for (final s in snaps) { balances.addAll(s.balances); orders.addAll(s.openOrders); positions.addAll(s.positions); }
    return AccountSnapshot(exchange: snaps.map((e)=>e.exchange).join(' + '), ts: DateTime.now().toUtc(), balances: balances, openOrders: orders, positions: positions);
  }
}