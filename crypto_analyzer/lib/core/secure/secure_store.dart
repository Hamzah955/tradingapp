import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStore {
  static const _storage = FlutterSecureStorage();
  static const _binanceKey = 'binance_api_key';
  static const _binanceSecret = 'binance_api_secret';
  static const _kucoinKey = 'kucoin_api_key';
  static const _kucoinSecret = 'kucoin_api_secret';
  static const _kucoinPass = 'kucoin_api_passphrase';

  static Future<void> saveBinance(String key, String secret) async {
    await _storage.write(key: _binanceKey, value: key);
    await _storage.write(key: _binanceSecret, value: secret);
  }
  static Future<(String?, String?)> loadBinance() async {
    final k = await _storage.read(key: _binanceKey);
    final s = await _storage.read(key: _binanceSecret);
    return (k, s);
  }

  static Future<void> saveKuCoin(String key, String secret, String pass) async {
    await _storage.write(key: _kucoinKey, value: key);
    await _storage.write(key: _kucoinSecret, value: secret);
    await _storage.write(key: _kucoinPass, value: pass);
  }
  static Future<(String?, String?, String?)> loadKuCoin() async {
    final k = await _storage.read(key: _kucoinKey);
    final s = await _storage.read(key: _kucoinSecret);
    final p = await _storage.read(key: _kucoinPass);
    return (k, s, p);
  }
}