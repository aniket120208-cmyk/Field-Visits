import '../models/visit.dart';

class SyncException implements Exception {
  const SyncException(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract interface class VisitSyncApi {
  Future<String> push(Visit visit);
}

class StubVisitSyncApi implements VisitSyncApi {
  StubVisitSyncApi({
    required this.isOnline,
    this.onlineLatency = const Duration(milliseconds: 850),
    this.offlineLatency = const Duration(milliseconds: 350),
  });

  final bool Function() isOnline;
  final Duration onlineLatency;
  final Duration offlineLatency;

  final Map<String, String> _receipts = {};
  final List<String> syncedVisitIds = [];
  int pushCount = 0;

  @override
  Future<String> push(Visit visit) async {
    final online = isOnline();
    pushCount += 1;
    await Future<void>.delayed(online ? onlineLatency : offlineLatency);
    if (!online) {
      throw const SyncException('No signal');
    }
    if (visit.shopName.trim().isEmpty) {
      throw const SyncException('Visit was rejected');
    }
    final receipt = 'stub-${visit.id}';
    _receipts[visit.id] = receipt;
    syncedVisitIds.add(visit.id);
    return receipt;
  }

  bool hasReceipt(String id) => _receipts.containsKey(id);
}
