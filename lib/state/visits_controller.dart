import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../data/visit_store.dart';
import '../models/visit.dart';
import '../services/visit_sync_api.dart';

typedef Clock = DateTime Function();

class VisitsController extends ChangeNotifier {
  VisitsController({
    required VisitStore store,
    required VisitSyncApi api,
    Clock? now,
    List<Duration>? retryDelays,
  }) : _store = store,
       _api = api,
       _now = now ?? DateTime.now,
       _retryDelays = List.unmodifiable(
         retryDelays ??
             const [
               Duration(seconds: 2),
               Duration(seconds: 4),
               Duration(seconds: 8),
               Duration(seconds: 16),
               Duration(seconds: 30),
             ],
       ) {
    if (_retryDelays.isEmpty) {
      throw ArgumentError.value(
        retryDelays,
        'retryDelays',
        'Must not be empty',
      );
    }
  }

  final VisitStore _store;
  final VisitSyncApi _api;
  final Clock _now;
  final List<Duration> _retryDelays;
  final Random _random = Random();

  List<Visit> _visits = [];
  bool _isLoading = true;
  bool _isOnline = true;
  bool _isSyncing = false;
  bool _syncQueued = false;
  bool _disposed = false;
  int _retryAttempt = 0;
  Timer? _retryTimer;
  Future<void> _writeQueue = Future<void>.value();

  bool get isLoading => _isLoading;

  bool get isOnline => _isOnline;

  bool get isSyncing => _isSyncing;

  DateTime get currentTime => _now();

  int get earlierVisitsCount => _visits.length - todayVisits.length;

  List<Visit> get todayVisits {
    final current = _now();
    return _visits
        .where((visit) => _isSameDay(visit.createdAt, current))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  int get todaySyncedCount =>
      todayVisits.where((visit) => visit.syncStatus.isSynced).length;

  int get todayUnsyncedCount => todayVisits.length - todaySyncedCount;

  Future<void> initialize() async {
    final storedVisits = await _store.loadVisits();
    final simulatedOffline = await _store.loadSimulatedOffline();
    if (_disposed) {
      return;
    }

    _visits = storedVisits
        .map(
          (visit) => visit.syncStatus == SyncStatus.syncing
              ? visit.copyWith(syncStatus: SyncStatus.pending)
              : visit,
        )
        .toList();
    _isOnline = !simulatedOffline;
    _isLoading = false;
    notifyListeners();

    if (_visits.any((visit) => visit.syncStatus.needsSync)) {
      unawaited(syncPending());
    }
  }

  Future<Visit> addVisit({
    required String shopName,
    required VisitOutcome outcome,
    required String note,
    String? photoBase64,
  }) async {
    final createdAt = _now();
    final visit = Visit(
      id: _createId(createdAt),
      shopName: shopName.trim(),
      outcome: outcome,
      note: note.trim(),
      createdAt: createdAt,
      syncStatus: SyncStatus.pending,
      photoBase64: photoBase64,
    );

    _visits = [visit, ..._visits];
    _retryAttempt = 0;
    notifyListeners();

    try {
      await _enqueueSave(List<Visit>.of(_visits));
    } catch (_) {
      _visits = _visits.where((item) => item.id != visit.id).toList();
      notifyListeners();
      rethrow;
    }

    if (!_disposed) {
      unawaited(syncPending());
    }
    return visit;
  }

  Future<void> setOnline(bool online) async {
    if (_isOnline == online) {
      return;
    }
    _isOnline = online;
    _retryAttempt = 0;
    _retryTimer?.cancel();
    _retryTimer = null;
    notifyListeners();

    try {
      await _store.saveSimulatedOffline(!online);
    } catch (_) {
      return;
    }

    if (online &&
        !_disposed &&
        _visits.any((visit) => visit.syncStatus.needsSync)) {
      unawaited(syncPending());
    }
  }

  Future<void> retryVisit(String id) async {
    final visit = _findVisit(id);
    if (visit == null ||
        visit.syncStatus == SyncStatus.synced ||
        visit.syncStatus == SyncStatus.syncing) {
      return;
    }

    _replace(visit.copyWith(syncStatus: SyncStatus.pending, clearError: true));
    _retryAttempt = 0;
    _retryTimer?.cancel();
    _retryTimer = null;
    notifyListeners();
    await _saveBestEffort();
    if (!_disposed) {
      await syncPending();
    }
  }

  Future<void> syncPending() async {
    if (_disposed || _isLoading) {
      return;
    }

    _retryTimer?.cancel();
    _retryTimer = null;

    if (_isSyncing) {
      _syncQueued = true;
      return;
    }
    if (!_visits.any((visit) => visit.syncStatus.needsSync)) {
      return;
    }

    _isSyncing = true;
    notifyListeners();
    try {
      do {
        _syncQueued = false;
        final pendingIds = _visits
            .where(
              (visit) =>
                  visit.syncStatus.needsSync &&
                  visit.syncStatus != SyncStatus.syncing,
            )
            .map((visit) => visit.id)
            .toList()
            .reversed
            .toList();

        for (final id in pendingIds) {
          if (_disposed) {
            break;
          }
          final synced = await _syncOne(id);
          if (!synced && !_isOnline) {
            break;
          }
        }
      } while (_syncQueued &&
          !_disposed &&
          _visits.any((visit) => visit.syncStatus.needsSync));
    } finally {
      _isSyncing = false;
      if (!_disposed) {
        notifyListeners();
        _scheduleRetryIfNeeded();
      }
    }
  }

  Future<bool> _syncOne(String id) async {
    final visit = _findVisit(id);
    if (visit == null || visit.syncStatus.isSynced) {
      return true;
    }

    final attempting = visit.copyWith(
      syncStatus: SyncStatus.syncing,
      syncAttempts: visit.syncAttempts + 1,
      clearError: true,
    );
    _replace(attempting);
    notifyListeners();

    try {
      await _enqueueSave(List<Visit>.of(_visits));
      await _api.push(attempting);
      if (_disposed) {
        return false;
      }
      final latest = _findVisit(id);
      if (latest == null) {
        return false;
      }
      _replace(
        latest.copyWith(
          syncStatus: SyncStatus.synced,
          syncedAt: _now(),
          clearError: true,
        ),
      );
      _retryAttempt = 0;
      notifyListeners();
      await _saveBestEffort();
      return true;
    } on SyncException catch (error) {
      return _markFailed(id, error.message);
    } catch (_) {
      return _markFailed(id, 'Sync failed');
    }
  }

  Future<bool> _markFailed(String id, String message) async {
    if (_disposed) {
      return false;
    }
    final latest = _findVisit(id);
    if (latest == null) {
      return false;
    }
    _replace(
      latest.copyWith(syncStatus: SyncStatus.failed, lastSyncError: message),
    );
    notifyListeners();
    await _saveBestEffort();
    return false;
  }

  void _scheduleRetryIfNeeded() {
    final hasUnsynced = _visits.any((visit) => visit.syncStatus.needsSync);
    if (!hasUnsynced) {
      _retryAttempt = 0;
      return;
    }
    if (_disposed || _retryTimer != null) {
      return;
    }

    final index = _retryAttempt < _retryDelays.length
        ? _retryAttempt
        : _retryDelays.length - 1;
    final delay = _retryDelays[index];
    _retryAttempt += 1;
    _retryTimer = Timer(delay, () {
      _retryTimer = null;
      unawaited(syncPending());
    });
  }

  Future<void> _enqueueSave(List<Visit> snapshot) {
    final completer = Completer<void>();
    _writeQueue = _writeQueue.then((_) async {
      try {
        await _store.saveVisits(snapshot);
        completer.complete();
      } catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    });
    return completer.future;
  }

  Future<void> _saveBestEffort() async {
    try {
      await _enqueueSave(List<Visit>.of(_visits));
    } catch (_) {
      return;
    }
  }

  Visit? _findVisit(String id) {
    for (final visit in _visits) {
      if (visit.id == id) {
        return visit;
      }
    }
    return null;
  }

  void _replace(Visit updated) {
    final index = _visits.indexWhere((visit) => visit.id == updated.id);
    if (index == -1) {
      return;
    }
    final next = List<Visit>.of(_visits);
    next[index] = updated;
    _visits = next;
  }

  String _createId(DateTime createdAt) {
    final timePart = createdAt.microsecondsSinceEpoch.toRadixString(36);
    final randomPart = _random.nextInt(1 << 30).toRadixString(36);
    return 'visit-$timePart-$randomPart';
  }

  static bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  void dispose() {
    _disposed = true;
    _retryTimer?.cancel();
    super.dispose();
  }
}
