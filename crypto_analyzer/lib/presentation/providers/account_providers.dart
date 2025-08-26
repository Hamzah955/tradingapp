import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/account.dart';
import '../../data/repositories/multi_account_repository.dart';
import '../../data/repositories/account_repository.dart' as mockrepo;

final accountRepoProvider = Provider<MultiAccountRepository>((ref) => MultiAccountRepository());

final accountSnapshotProvider = FutureProvider<AccountSnapshot>((ref) async {
  final repo = ref.watch(accountRepoProvider);
  final snap = await repo.getSnapshot();
  if (snap.balances.isEmpty && snap.openOrders.isEmpty && snap.positions.isEmpty) {
    // fallback to mock to populate UI nicely
    return mockrepo.MockAccountRepository().getSnapshot();
  }
  return snap;
});