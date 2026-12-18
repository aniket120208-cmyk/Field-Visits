import 'package:field_visits/app.dart';
import 'package:field_visits/data/visit_store.dart';
import 'package:field_visits/models/visit.dart';
import 'package:field_visits/services/visit_sync_api.dart';
import 'package:field_visits/state/visits_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _loadAppFonts() async {
  final manrope = FontLoader('Manrope')
    ..addFont(rootBundle.load('assets/fonts/Manrope.ttf'));
  final serif = FontLoader('InstrumentSerif')
    ..addFont(rootBundle.load('assets/fonts/InstrumentSerif-Regular.ttf'))
    ..addFont(rootBundle.load('assets/fonts/InstrumentSerif-Italic.ttf'));
  await Future.wait([manrope.load(), serif.load()]);
}

void main() {
  final now = DateTime(2026, 12, 18, 14, 30);

  testWidgets('log a visit offline, reconnect, and keep it after restart', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(430, 932);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await _loadAppFonts();

    final store = MemoryVisitStore();
    late final VisitsController controller;
    controller = VisitsController(
      store: store,
      api: StubVisitSyncApi(
        isOnline: () => controller.isOnline,
        onlineLatency: const Duration(milliseconds: 50),
        offlineLatency: const Duration(milliseconds: 20),
      ),
      now: () => now,
      retryDelays: const [Duration(seconds: 2), Duration(seconds: 4)],
    );
    await controller.initialize();

    await tester.pumpWidget(FieldVisitsApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('No visits yet today'), findsOneWidget);
    expect(find.text("You're online"), findsOneWidget);
    expect(find.text('0 synced'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('network-toggle')));
    await tester.pump();
    expect(find.text("You're offline"), findsOneWidget);
    expect(controller.isOnline, isFalse);

    await tester.tap(find.byKey(const ValueKey('log-visit-button')));
    await tester.pumpAndSettle();
    expect(find.text('SHOP NAME'), findsOneWidget);
    expect(find.text('HOW DID IT GO?'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('save-visit-button')));
    await tester.pump();
    expect(find.text('Add the shop name to continue.'), findsOneWidget);
    expect(find.text('Pick an outcome to continue.'), findsOneWidget);
    expect(controller.todayVisits, isEmpty);

    await tester.enterText(
      find.byKey(const ValueKey('shop-name-field')),
      'Sharma General Store',
    );
    await tester.tap(find.byKey(const ValueKey('outcome-interested')));
    await tester.enterText(
      find.byKey(const ValueKey('note-field')),
      'Owner wants a follow-up on Friday.',
    );
    await tester.pump();
    expect(find.text('Wants to hear more'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('save-visit-button')));
    await tester.pumpAndSettle();

    expect(find.text('Sharma General Store'), findsOneWidget);
    expect(find.text('Interested'), findsOneWidget);
    expect(find.text('Owner wants a follow-up on Friday.'), findsOneWidget);
    expect(find.text("You're offline"), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 50));
    expect(controller.todayVisits.single.syncStatus, SyncStatus.failed);
    expect(find.text('Not synced'), findsOneWidget);
    expect(find.textContaining('No signal'), findsOneWidget);
    expect(store.snapshot.single.syncStatus, SyncStatus.failed);

    await tester.tap(find.byKey(const ValueKey('network-toggle')));
    await tester.pump();
    expect(find.text("You're online"), findsOneWidget);
    expect(controller.isOnline, isTrue);

    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    expect(controller.todayVisits.single.syncStatus, SyncStatus.synced);
    expect(find.text('Synced'), findsOneWidget);
    expect(find.text('All 1 synced'), findsOneWidget);
    expect(store.snapshot.single.syncStatus, SyncStatus.synced);

    late final VisitsController restartedController;
    restartedController = VisitsController(
      store: store,
      api: StubVisitSyncApi(
        isOnline: () => restartedController.isOnline,
        onlineLatency: const Duration(milliseconds: 50),
        offlineLatency: const Duration(milliseconds: 20),
      ),
      now: () => now,
      retryDelays: const [Duration(seconds: 2), Duration(seconds: 4)],
    );
    await restartedController.initialize();

    await tester.pumpWidget(
      FieldVisitsApp(
        key: const ValueKey('restarted-app'),
        controller: restartedController,
      ),
    );
    await tester.pumpAndSettle();
    controller.dispose();

    expect(find.text('Sharma General Store'), findsOneWidget);
    expect(find.text('Owner wants a follow-up on Friday.'), findsOneWidget);
    expect(find.text('Synced'), findsOneWidget);
    expect(find.text('All 1 synced'), findsOneWidget);
    expect(
      restartedController.todayVisits.single.syncStatus,
      SyncStatus.synced,
    );

    restartedController.dispose();
  });
}
