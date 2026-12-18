import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:field_visits/data/visit_store.dart';
import 'package:field_visits/models/visit.dart';
import 'package:field_visits/services/visit_sync_api.dart';
import 'package:field_visits/state/visits_controller.dart';
import 'package:flutter_test/flutter_test.dart';

class ScriptedSyncApi implements VisitSyncApi {
  ScriptedSyncApi({
    required List<SyncException?> outcomes,
    this.latency = const Duration(milliseconds: 100),
  }) : assert(outcomes.isNotEmpty),
       _outcomes = outcomes;

  final List<SyncException?> _outcomes;
  final Duration latency;
  final List<Visit> pushed = [];

  int get calls => pushed.length;

  @override
  Future<String> push(Visit visit) async {
    final callIndex = pushed.length;
    pushed.add(visit);
    final scripted =
        _outcomes[callIndex < _outcomes.length
            ? callIndex
            : _outcomes.length - 1];
    await Future<void>.delayed(latency);
    if (scripted != null) {
      throw scripted;
    }
    return 'receipt-${visit.id}-$callIndex';
  }
}

void main() {
  final now = DateTime(2026, 12, 18, 10, 30);

  group('sync retry', () {
    test(
      'retries failures with backoff and succeeds when the stub recovers',
      () {
        fakeAsync((async) {
          final store = MemoryVisitStore();
          final api = ScriptedSyncApi(
            outcomes: [
              const SyncException('Server unavailable'),
              const SyncException('Server unavailable'),
              null,
            ],
          );
          final controller = VisitsController(
            store: store,
            api: api,
            now: () => now,
            retryDelays: const [
              Duration(seconds: 2),
              Duration(seconds: 4),
              Duration(seconds: 8),
            ],
          );

          unawaited(controller.initialize());
          async.flushMicrotasks();
          expect(controller.isLoading, isFalse);

          unawaited(
            controller.addVisit(
              shopName: 'Sharma General Store',
              outcome: VisitOutcome.orderPlaced,
              note: 'Wants ten units before Friday.',
            ),
          );
          async.flushMicrotasks();

          expect(api.calls, 1);
          expect(controller.todayVisits.single.syncStatus, SyncStatus.syncing);

          async.elapse(const Duration(milliseconds: 100));
          async.flushMicrotasks();
          expect(controller.todayVisits.single.syncStatus, SyncStatus.failed);
          expect(controller.todayVisits.single.syncAttempts, 1);
          expect(
            controller.todayVisits.single.lastSyncError,
            'Server unavailable',
          );
          expect(store.snapshot.single.syncStatus, SyncStatus.failed);

          async.elapse(const Duration(seconds: 1));
          async.flushMicrotasks();
          expect(api.calls, 1);

          async.elapse(const Duration(seconds: 1));
          async.flushMicrotasks();
          expect(api.calls, 2);
          expect(controller.todayVisits.single.syncStatus, SyncStatus.syncing);
          expect(controller.todayVisits.single.syncAttempts, 2);

          async.elapse(const Duration(milliseconds: 100));
          async.flushMicrotasks();
          expect(controller.todayVisits.single.syncStatus, SyncStatus.failed);

          async.elapse(const Duration(seconds: 3, milliseconds: 900));
          async.flushMicrotasks();
          expect(api.calls, 2);

          async.elapse(const Duration(milliseconds: 100));
          async.flushMicrotasks();
          expect(api.calls, 3);
          expect(controller.todayVisits.single.syncStatus, SyncStatus.syncing);

          async.elapse(const Duration(milliseconds: 100));
          async.flushMicrotasks();
          final synced = controller.todayVisits.single;
          expect(synced.syncStatus, SyncStatus.synced);
          expect(synced.syncAttempts, 3);
          expect(synced.syncedAt, now);
          expect(synced.lastSyncError, isNull);
          expect(store.snapshot.single.syncStatus, SyncStatus.synced);

          async.elapse(const Duration(minutes: 2));
          async.flushMicrotasks();
          expect(api.calls, 3);

          controller.dispose();
        });
      },
    );

    test('manual retry skips the remaining backoff', () {
      fakeAsync((async) {
        final store = MemoryVisitStore();
        final api = ScriptedSyncApi(
          outcomes: [const SyncException('Server unavailable'), null],
        );
        final controller = VisitsController(
          store: store,
          api: api,
          now: () => now,
          retryDelays: const [Duration(seconds: 30)],
        );

        unawaited(controller.initialize());
        async.flushMicrotasks();
        unawaited(
          controller.addVisit(
            shopName: 'Lakshmi Tea Stall',
            outcome: VisitOutcome.followUp,
            note: '',
          ),
        );
        async.flushMicrotasks();
        async.elapse(const Duration(milliseconds: 100));
        async.flushMicrotasks();

        final failed = controller.todayVisits.single;
        expect(failed.syncStatus, SyncStatus.failed);

        unawaited(controller.retryVisit(failed.id));
        async.flushMicrotasks();
        expect(api.calls, 2);
        expect(controller.todayVisits.single.syncStatus, SyncStatus.syncing);

        async.elapse(const Duration(milliseconds: 100));
        async.flushMicrotasks();
        expect(controller.todayVisits.single.syncStatus, SyncStatus.synced);
        expect(controller.todayVisits.single.syncAttempts, 2);

        controller.dispose();
      });
    });

    test('visits survive restart and sync when the network returns', () {
      fakeAsync((async) {
        final store = MemoryVisitStore(offline: true);
        late VisitsController first;
        final firstApi = StubVisitSyncApi(
          isOnline: () => first.isOnline,
          onlineLatency: const Duration(milliseconds: 100),
          offlineLatency: const Duration(milliseconds: 40),
        );
        first = VisitsController(
          store: store,
          api: firstApi,
          now: () => now,
          retryDelays: const [Duration(seconds: 2), Duration(seconds: 4)],
        );

        unawaited(first.initialize());
        async.flushMicrotasks();
        expect(first.isOnline, isFalse);

        unawaited(
          first.addVisit(
            shopName: 'Sharma General Store',
            outcome: VisitOutcome.interested,
            note: 'Wants a call after the festival.',
          ),
        );
        async.flushMicrotasks();
        expect(first.todayVisits.single.syncStatus, SyncStatus.syncing);

        async.elapse(const Duration(milliseconds: 40));
        async.flushMicrotasks();
        expect(first.todayVisits.single.syncStatus, SyncStatus.failed);
        expect(first.todayVisits.single.lastSyncError, 'No signal');
        expect(store.snapshot, hasLength(1));
        expect(store.snapshot.single.syncStatus, SyncStatus.failed);
        first.dispose();

        late VisitsController second;
        final secondApi = StubVisitSyncApi(
          isOnline: () => second.isOnline,
          onlineLatency: const Duration(milliseconds: 100),
          offlineLatency: const Duration(milliseconds: 40),
        );
        second = VisitsController(
          store: store,
          api: secondApi,
          now: () => now,
          retryDelays: const [Duration(seconds: 2), Duration(seconds: 4)],
        );

        unawaited(second.initialize());
        async.flushMicrotasks();
        expect(second.isOnline, isFalse);
        expect(second.todayVisits, hasLength(1));
        expect(second.todayVisits.single.shopName, 'Sharma General Store');
        expect(second.todayVisits.single.outcome, VisitOutcome.interested);
        expect(
          second.todayVisits.single.note,
          'Wants a call after the festival.',
        );
        expect(second.todayVisits.single.syncStatus, SyncStatus.syncing);

        async.elapse(const Duration(milliseconds: 40));
        async.flushMicrotasks();
        expect(second.todayVisits.single.syncStatus, SyncStatus.failed);
        expect(second.todayVisits.single.syncAttempts, 2);
        expect(secondApi.syncedVisitIds, isEmpty);

        unawaited(second.setOnline(true));
        async.flushMicrotasks();
        expect(second.isOnline, isTrue);
        expect(secondApi.pushCount, 2);
        expect(second.todayVisits.single.syncStatus, SyncStatus.syncing);

        async.elapse(const Duration(milliseconds: 100));
        async.flushMicrotasks();
        final synced = second.todayVisits.single;
        expect(synced.syncStatus, SyncStatus.synced);
        expect(synced.syncAttempts, 3);
        expect(secondApi.syncedVisitIds, [synced.id]);
        expect(store.snapshot.single.syncStatus, SyncStatus.synced);

        async.elapse(const Duration(minutes: 1));
        async.flushMicrotasks();
        expect(secondApi.pushCount, 2);
        second.dispose();

        late VisitsController third;
        final thirdApi = StubVisitSyncApi(isOnline: () => third.isOnline);
        third = VisitsController(
          store: store,
          api: thirdApi,
          now: () => now,
          retryDelays: const [Duration(seconds: 2)],
        );
        unawaited(third.initialize());
        async.flushMicrotasks();
        expect(third.isOnline, isTrue);
        expect(third.todayVisits.single.syncStatus, SyncStatus.synced);
        expect(third.todayVisits.single.shopName, 'Sharma General Store');
        expect(thirdApi.pushCount, 0);
        third.dispose();
      });
    });

    test(
      'unfinished sync attempts restart as pending and queue oldest first',
      () {
        fakeAsync((async) {
          final interrupted = Visit(
            id: 'visit-interrupted',
            shopName: 'Old Market Kirana',
            outcome: VisitOutcome.followUp,
            note: '',
            createdAt: now.subtract(const Duration(minutes: 20)),
            syncStatus: SyncStatus.syncing,
            syncAttempts: 1,
          );
          final store = MemoryVisitStore(visits: [interrupted]);
          final api = ScriptedSyncApi(
            outcomes: [null],
            latency: const Duration(milliseconds: 50),
          );
          final controller = VisitsController(
            store: store,
            api: api,
            now: () => now,
            retryDelays: const [Duration(seconds: 2)],
          );

          unawaited(controller.initialize());
          async.flushMicrotasks();
          expect(controller.todayVisits.single.syncStatus, SyncStatus.syncing);
          expect(controller.todayVisits.single.syncAttempts, 2);

          unawaited(
            controller.addVisit(
              shopName: 'Newer Corner Shop',
              outcome: VisitOutcome.shopClosed,
              note: '',
            ),
          );
          async.flushMicrotasks();

          async.elapse(const Duration(milliseconds: 50));
          async.flushMicrotasks();
          expect(api.pushed.map((visit) => visit.id).toList(), [
            'visit-interrupted',
            controller.todayVisits.first.id,
          ]);
          expect(api.calls, 2);

          async.elapse(const Duration(milliseconds: 50));
          async.flushMicrotasks();
          expect(
            controller.todayVisits.every(
              (visit) => visit.syncStatus == SyncStatus.synced,
            ),
            isTrue,
          );
          expect(controller.todayVisits.first.shopName, 'Newer Corner Shop');
          controller.dispose();
        });
      },
    );
  });
}
