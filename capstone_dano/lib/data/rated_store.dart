import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Remembers, on this device only, which teachers and events the student
/// already rated. Nothing here is sent to Firestore, so ratings stay anonymous.
class RatedStore {
  static const _key = 'rated_targets';

  static final ValueNotifier<Set<String>> rated = ValueNotifier<Set<String>>({});

  static Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      rated.value = (prefs.getStringList(_key) ?? <String>[]).toSet();
    } catch (_) {
      // If storage is unavailable, just start with nothing marked.
    }
  }

  static Future<void> add(String name) async {
    if (rated.value.contains(name)) return;
    rated.value = {...rated.value, name}; // new set so listeners update
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_key, rated.value.toList());
    } catch (_) {
      // Still marked for this session even if it could not be saved.
    }
  }
}
