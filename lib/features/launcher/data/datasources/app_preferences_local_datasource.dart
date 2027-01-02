import 'dart:convert';

import 'package:nan_retro/core/constants/storage_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Local [SharedPreferences] data source for hidden and renamed apps.
final class AppPreferencesLocalDataSource {
  const AppPreferencesLocalDataSource(this._prefs);

  final SharedPreferences _prefs;

  Set<String> loadHiddenAppKeys() {
    final stored = _prefs.getStringList(StorageKeys.hiddenAppsList);
    if (stored == null || stored.isEmpty) return const <String>{};
    return stored.where((k) => k.trim().isNotEmpty).toSet();
  }

  Future<void> saveHiddenAppKeys(Set<String> keys) async {
    await _prefs.setStringList(
      StorageKeys.hiddenAppsList,
      keys.toList(growable: false),
    );
  }

  Map<String, String> loadRenamedApps() {
    final raw = _prefs.getString(StorageKeys.renamedAppsMap);
    if (raw == null || raw.trim().isEmpty) return const <String, String>{};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return const <String, String>{};
      final result = <String, String>{};
      decoded.forEach((key, value) {
        if (key is String && value is String) {
          final trimmedKey = key.trim();
          final trimmedValue = value.trim();
          if (trimmedKey.isNotEmpty && trimmedValue.isNotEmpty) {
            result[trimmedKey] = trimmedValue;
          }
        }
      });
      return result;
    } catch (_) {
      return const <String, String>{};
    }
  }

  Future<void> saveRenamedApps(Map<String, String> renamed) async {
    await _prefs.setString(StorageKeys.renamedAppsMap, jsonEncode(renamed));
  }
}
