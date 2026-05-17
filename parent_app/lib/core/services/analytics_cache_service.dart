import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:shared_core/shared_core.dart';

class CachedAnalyticsActions {
  final String childId;
  final List<ActionItem> actions;
  final DateTime savedAt;

  const CachedAnalyticsActions({
    required this.childId,
    required this.actions,
    required this.savedAt,
  });
}

class AnalyticsCacheService {
  Future<Directory> get _directory async {
    final dir = await getApplicationDocumentsDirectory();
    final analyticsDir = Directory('${dir.path}/dailyspark_analytics');
    if (!await analyticsDir.exists()) {
      await analyticsDir.create(recursive: true);
    }
    return analyticsDir;
  }

  Future<CachedAnalyticsActions?> loadActions(String childId) async {
    try {
      final file = await _actionsFile(childId);
      if (!await file.exists()) return null;

      final decoded =
          jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      final actionsJson = decoded['actions'] as List<dynamic>? ?? const [];
      final actions =
          actionsJson
              .whereType<Map>()
              .map(
                (item) => ActionItem.fromJson(Map<String, dynamic>.from(item)),
              )
              .toList()
            ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

      return CachedAnalyticsActions(
        childId: childId,
        actions: actions,
        savedAt:
            DateTime.tryParse(decoded['saved_at']?.toString() ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0),
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> saveActions(String childId, List<ActionItem> actions) async {
    final file = await _actionsFile(childId);
    final sorted = List<ActionItem>.from(actions)
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    await file.writeAsString(
      jsonEncode({
        'child_id': childId,
        'saved_at': DateTime.now().toUtc().toIso8601String(),
        'actions': sorted.map((action) => action.toJson()).toList(),
      }),
    );
  }

  Future<void> clearActions(String childId) async {
    try {
      final file = await _actionsFile(childId);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Best-effort cache clearing.
    }
  }

  Future<bool> loadPredictionAlertsEnabled(String childId) async {
    final prefs = await _readPreferences();
    return prefs['prediction_alerts_$childId'] == true;
  }

  Future<void> savePredictionAlertsEnabled(String childId, bool enabled) async {
    final prefs = await _readPreferences();
    prefs['prediction_alerts_$childId'] = enabled;
    final file = await _preferencesFile();
    await file.writeAsString(jsonEncode(prefs));
  }

  Future<File> _actionsFile(String childId) async {
    final dir = await _directory;
    return File('${dir.path}/actions_${_safeName(childId)}.json');
  }

  Future<File> _preferencesFile() async {
    final dir = await _directory;
    return File('${dir.path}/preferences.json');
  }

  Future<Map<String, dynamic>> _readPreferences() async {
    try {
      final file = await _preferencesFile();
      if (!await file.exists()) return <String, dynamic>{};
      return Map<String, dynamic>.from(
        jsonDecode(await file.readAsString()) as Map,
      );
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  String _safeName(String value) {
    return value.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
  }
}
