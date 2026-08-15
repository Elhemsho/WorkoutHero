import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'exercise.dart';
import 'set_result.dart';

class WorkoutHistoryEntry {
  final DateTime date;
  final String? planId;
  final String? planName;
  final List<Exercise> planExercises;
  final Map<Exercise, List<SetResult>> results;
  final Map<Exercise, int> targetReps;

  WorkoutHistoryEntry({
    required this.date,
    this.planId,
    this.planName,
    this.planExercises = const [],
    required this.results,
    required this.targetReps,
  });

  int get totalReps => results.values.fold<int>(
      0,
      (sum, sets) =>
          sum + sets.fold<int>(0, (s, r) => s + r.leftReps + r.rightReps));

  Duration get totalDuration => results.values.fold<Duration>(
      Duration.zero,
      (sum, sets) =>
          sum + sets.fold<Duration>(Duration.zero, (d, r) => d + r.duration));

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'planId': planId,
        'planName': planName,
        'planExercises': planExercises.map((e) => e.name).toList(),
        'results': results
            .map((k, v) => MapEntry(k.name, v.map((s) => s.toJson()).toList())),
        'targetReps': targetReps.map((k, v) => MapEntry(k.name, v)),
      };

  factory WorkoutHistoryEntry.fromJson(Map<String, dynamic> json) =>
      WorkoutHistoryEntry(
        date: DateTime.parse(json['date'] as String),
        planId: json['planId'] as String?,
        planName: json['planName'] as String?,
        planExercises: ((json['planExercises'] as List?) ?? [])
            .map((n) => Exercise.values.byName(n as String))
            .toList(),
        results: (json['results'] as Map<String, dynamic>).map(
          (k, v) => MapEntry(
            Exercise.values.byName(k),
            (v as List)
                .map((e) => SetResult.fromJson(e as Map<String, dynamic>))
                .toList(),
          ),
        ),
        targetReps: (json['targetReps'] as Map<String, dynamic>).map(
          (k, v) => MapEntry(Exercise.values.byName(k), v as int),
        ),
      );
}

class WorkoutHistoryService {
  static const _key = 'workout_history';

  // NEU: zählt hoch bei jeder Änderung. Listener (z.B. Profil-Screen)
  // reagieren darauf auch wenn sie gerade nicht sichtbar sind.
  static final ValueNotifier<int> version = ValueNotifier(0);

  static Future<List<WorkoutHistoryEntry>> getAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? [];
    final list =
        raw.map((s) => WorkoutHistoryEntry.fromJson(jsonDecode(s))).toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  static Future<void> add(WorkoutHistoryEntry entry) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? [];
    raw.add(jsonEncode(entry.toJson()));
    await prefs.setStringList(_key, raw);
    version.value++; // NEU
  }
}