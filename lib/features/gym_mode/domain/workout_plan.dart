import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'exercise.dart';
import '../../../core/user_scope.dart';

class WorkoutPlan {
  final String id;
  String name;
  bool isFavorite;
  List<Exercise> exercises;

  WorkoutPlan({
    required this.id,
    required this.name,
    this.isFavorite = false,
    List<Exercise>? exercises,
  }) : exercises = exercises ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'isFavorite': isFavorite,
        'exercises': exercises.map((e) => e.name).toList(),
      };

  factory WorkoutPlan.fromJson(Map<String, dynamic> json) => WorkoutPlan(
        id: json['id'] as String,
        name: json['name'] as String,
        isFavorite: json['isFavorite'] as bool? ?? false,
        exercises: (json['exercises'] as List)
            .map((n) => Exercise.values.byName(n as String))
            .toList(),
      );
}

class WorkoutPlanService {
  static const _baseKey = 'workout_plans';

  static Future<List<WorkoutPlan>> getAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(UserScope.key(_baseKey)) ?? [];
    return raw.map((s) => WorkoutPlan.fromJson(jsonDecode(s))).toList();
  }

  static Future<void> saveAll(List<WorkoutPlan> plans) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      UserScope.key(_baseKey),
      plans.map((p) => jsonEncode(p.toJson())).toList(),
    );
  }

  static Future<WorkoutPlan> createPlan(String name) async {
    final plans = await getAll();
    final plan = WorkoutPlan(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
    );
    plans.add(plan);
    await saveAll(plans);
    return plan;
  }

  static Future<void> updatePlan(WorkoutPlan updated) async {
    final plans = await getAll();
    final index = plans.indexWhere((p) => p.id == updated.id);
    if (index != -1) {
      plans[index] = updated;
      await saveAll(plans);
    }
  }

  static Future<void> deletePlan(String id) async {
    final plans = await getAll();
    plans.removeWhere((p) => p.id == id);
    await saveAll(plans);
  }

  static Future<void> addExerciseToPlan(String planId, Exercise exercise) async {
    final plans = await getAll();
    final plan = plans.firstWhere((p) => p.id == planId);
    plan.exercises.add(exercise);
    await saveAll(plans);
  }
}