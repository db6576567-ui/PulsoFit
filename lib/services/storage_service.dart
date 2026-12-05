import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/profile.dart';
import '../models/workout.dart';

/// Persistencia local (SharedPreferences con JSON).
class StorageService {
  static const _workoutsKey = 'workouts';
  static const _profileKey = 'profile';

  Future<List<Workout>> loadWorkouts() async {
    final prefs = await SharedPreferences.getInstance();
    final result = <Workout>[];
    for (final raw in prefs.getStringList(_workoutsKey) ?? <String>[]) {
      try {
        result.add(Workout.fromJson(jsonDecode(raw) as Map<String, dynamic>));
      } catch (e) {
        debugPrint('Registro dañado, se omite: $e');
      }
    }
    result.sort((a, b) => b.date.compareTo(a.date));
    return result;
  }

  Future<void> saveWorkout(Workout w) async =>
      _write([w, ...await loadWorkouts()]);

  Future<void> deleteWorkout(Workout w) async {
    final all = await loadWorkouts();
    all.removeWhere((e) => e.date == w.date);
    await _write(all);
  }

  Future<void> _write(List<Workout> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        _workoutsKey, [for (final w in list) jsonEncode(w.toJson())]);
  }

  /// Borra la cuenta y todo el historial.
  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  Future<Profile> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_profileKey);
    if (raw == null) return const Profile();
    return Profile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveProfile(Profile p) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, jsonEncode(p.toJson()));
  }
}
