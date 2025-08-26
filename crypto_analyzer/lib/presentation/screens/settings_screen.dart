import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/secure/secure_store.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});
  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _bKey = TextEditingController();
  final _bSecret = TextEditingController();
  final _kKey = TextEditingController();
  final _kSecret = TextEditingController();
  final _kPass = TextEditingController();

  @override
  void dispose() {
    _bKey.dispose(); _bSecret.dispose(); _kKey.dispose(); _kSecret.dispose(); _kPass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(apiKeysProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('إعدادات المفاتيح')),
      body: async.when(
        data: (keys) {
          _bKey.text = keys.binanceKey ?? '';
          _bSecret.text = keys.binanceSecret ?? '';
          _kKey.text = keys.kucoinKey ?? '';
          _kSecret.text = keys.kucoinSecret ?? '';
          _kPass.text = keys.kucoinPass ?? '';
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('Binance (Read-only API)', style: TextStyle(fontWeight: FontWeight.bold)),
              TextField(controller: _bKey, decoration: const InputDecoration(labelText: 'API Key')),
              TextField(controller: _bSecret, decoration: const InputDecoration(labelText: 'Secret'), obscureText: true),
              const SizedBox(height: 12),
              ElevatedButton.icon(onPressed: () async {
                await SecureStore.saveBinance(_bKey.text.trim(), _bSecret.text.trim());
                if (context.mounted) Navigator.pop(context, true);
              }, icon: const Icon(Icons.save), label: const Text('حفظ Binance')),
              const Divider(height: 32),
              const Text('KuCoin (Read-only API)', style: TextStyle(fontWeight: FontWeight.bold)),
              TextField(controller: _kKey, decoration: const InputDecoration(labelText: 'API Key')),
              TextField(controller: _kSecret, decoration: const InputDecoration(labelText: 'Secret'), obscureText: true),
              TextField(controller: _kPass, decoration: const InputDecoration(labelText: 'Passphrase'), obscureText: true),
              const SizedBox(height: 12),
              ElevatedButton.icon(onPressed: () async {
                await SecureStore.saveKuCoin(_kKey.text.trim(), _kSecret.text.trim(), _kPass.text.trim());
                if (context.mounted) Navigator.pop(context, true);
              }, icon: const Icon(Icons.save), label: const Text('حفظ KuCoin')),
              const SizedBox(height: 24),
              const Text('ملاحظة: استخدم صلاحيات القراءة فقط (Read-Only).'),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('خطأ: $e')),
      ),
    );
  }
}