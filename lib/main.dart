import 'package:flutter/material.dart';

import 'app.dart';
import 'data/visit_store.dart';
import 'services/visit_sync_api.dart';
import 'state/visits_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final store = SharedPreferencesVisitStore();
  late final VisitsController controller;
  final api = StubVisitSyncApi(isOnline: () => controller.isOnline);
  controller = VisitsController(store: store, api: api);

  await controller.initialize();
  runApp(FieldVisitsApp(controller: controller));
}
