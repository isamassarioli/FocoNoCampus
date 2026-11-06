import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/activity.dart';

abstract interface class ActivityStore {
  Future<List<Activity>> load(String enrollmentNumber);
  Future<void> save(String enrollmentNumber, List<Activity> activities);
}

class LocalActivityStore implements ActivityStore {
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();

  String _key(String enrollmentNumber) => 'activities.v1.$enrollmentNumber';

  @override
  Future<List<Activity>> load(String enrollmentNumber) async {
    final raw = await _preferences.getString(_key(enrollmentNumber));
    if (raw == null) return [];
    return (jsonDecode(raw) as List<dynamic>)
        .map((item) => Activity.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> save(String enrollmentNumber, List<Activity> activities) =>
      _preferences.setString(
        _key(enrollmentNumber),
        jsonEncode(activities.map((activity) => activity.toJson()).toList()),
      );
}
