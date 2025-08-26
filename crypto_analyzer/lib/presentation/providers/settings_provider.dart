import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/secure/secure_store.dart';

class ApiKeys {
  final String? binanceKey;
  final String? binanceSecret;
  final String? kucoinKey;
  final String? kucoinSecret;
  final String? kucoinPass;
  const ApiKeys({this.binanceKey, this.binanceSecret, this.kucoinKey, this.kucoinSecret, this.kucoinPass});
  bool get hasAny => (binanceKey?.isNotEmpty == true && binanceSecret?.isNotEmpty == true) ||
                     (kucoinKey?.isNotEmpty == true && kucoinSecret?.isNotEmpty == true && kucoinPass?.isNotEmpty == true);
}

final apiKeysProvider = FutureProvider<ApiKeys>((ref) async {
  final (bk, bs) = await SecureStore.loadBinance();
  final (kk, ks, kp) = await SecureStore.loadKuCoin();
  return ApiKeys(binanceKey: bk, binanceSecret: bs, kucoinKey: kk, kucoinSecret: ks, kucoinPass: kp);
});