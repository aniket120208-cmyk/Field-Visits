import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/visit.dart';

abstract interface class VisitStore {
  Future<List<Visit>> loadVisits();

  Future<void> saveVisits(List<Visit> visits);

  Future<bool> loadSimulatedOffline();

  Future<void> saveSimulatedOffline(bool offline);
}

class SharedPreferencesVisitStore implements VisitStore {
  static const _visitsKey = 'field_visits.visits.v1';
  static const _offlineKey = 'field_visits.simulated_offline';

  @override
  Future<List<Visit>> loadVisits() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_visitsKey);
    if (raw == null || raw.isEmpty) {
      return [];
    }

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final entries = decoded['visits'] as List<dynamic>? ?? [];
      return entries
          .whereType<Map<String, dynamic>>()
          .map(Visit.fromJson)
          .where((visit) => visit.id.isNotEmpty)
          .toList();
    } on FormatException {
      return [];
    } on TypeError {
      return [];
    }
  }

  @override
  Future<void> saveVisits(List<Visit> visits) async {
    final preferences = await SharedPreferences.getInstance();
    final payload = jsonEncode({
      'version': 1,
      'visits': visits.map((visit) => visit.toJson()).toList(),
    });
    final saved = await preferences.setString(_visitsKey, payload);
    if (!saved) {
      throw StateError('Could not write visits to local storage');
    }
  }

  @override
  Future<bool> loadSimulatedOffline() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_offlineKey) ?? false;
  }

  @override
  Future<void> saveSimulatedOffline(bool offline) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_offlineKey, offline);
  }
}

class MemoryVisitStore implements VisitStore {
  MemoryVisitStore({List<Visit>? visits, bool offline = false})
    : _visits = List.of(visits ?? const []),
      _offline = offline;

  List<Visit> _visits;
  bool _offline;

  List<Visit> get snapshot => List.unmodifiable(_visits);

  @override
  Future<List<Visit>> loadVisits() async => List.of(_visits);

  @override
  Future<void> saveVisits(List<Visit> visits) async {
    _visits = List.of(visits);
  }

  @override
  Future<bool> loadSimulatedOffline() async => _offline;

  @override
  Future<void> saveSimulatedOffline(bool offline) async {
    _offline = offline;
  }
}
