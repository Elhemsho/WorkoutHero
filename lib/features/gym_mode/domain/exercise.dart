enum MuscleGroup {
  biceps,
  triceps,
  chest,
  back,
  shoulders,
  abs,
  frontThigh,
  backThigh,
  glutes,
  calves,
}

enum EquipmentType { bodyweight, freeWeight, machine }

enum Exercise {
  bicepCurls('Bicep Curls', [MuscleGroup.biceps], EquipmentType.freeWeight),
  tricepExtension('Tricep Extension', [MuscleGroup.triceps], EquipmentType.freeWeight),
  pushups('Push-ups', [MuscleGroup.chest, MuscleGroup.triceps, MuscleGroup.shoulders], EquipmentType.bodyweight),
  benchPress('Bench Press', [MuscleGroup.chest, MuscleGroup.triceps, MuscleGroup.shoulders], EquipmentType.freeWeight),
  chestFly('Chest Fly', [MuscleGroup.chest], EquipmentType.machine),
  pullUps('Pull-ups', [MuscleGroup.back, MuscleGroup.biceps], EquipmentType.bodyweight),
  latPulldown('Lat Pulldown', [MuscleGroup.back, MuscleGroup.biceps], EquipmentType.machine),
  barbellRow('Barbell Row', [MuscleGroup.back, MuscleGroup.biceps], EquipmentType.freeWeight),
  deadlift('Deadlift', [MuscleGroup.back, MuscleGroup.backThigh, MuscleGroup.glutes], EquipmentType.freeWeight),
  squats('Squats', [MuscleGroup.frontThigh, MuscleGroup.glutes, MuscleGroup.backThigh], EquipmentType.freeWeight),
  legPress('Leg Press', [MuscleGroup.frontThigh, MuscleGroup.glutes], EquipmentType.machine),
  legExtension('Leg Extension', [MuscleGroup.frontThigh], EquipmentType.machine),
  legCurl('Leg Curl', [MuscleGroup.backThigh], EquipmentType.machine),
  calfRaise('Calf Raise', [MuscleGroup.calves], EquipmentType.machine),
  gluteBridge('Glute Bridge', [MuscleGroup.glutes, MuscleGroup.backThigh], EquipmentType.bodyweight),
  shoulderPress('Shoulder Press', [MuscleGroup.shoulders], EquipmentType.freeWeight),
  overheadPress('Overhead Press', [MuscleGroup.shoulders, MuscleGroup.triceps], EquipmentType.freeWeight),
  dips('Dips', [MuscleGroup.triceps, MuscleGroup.chest], EquipmentType.bodyweight),
  plank('Plank Variations', [MuscleGroup.abs], EquipmentType.bodyweight),
  mountainClimbers('Mountain Climbers', [MuscleGroup.abs, MuscleGroup.shoulders], EquipmentType.bodyweight),
  burpees('Burpees', [MuscleGroup.frontThigh, MuscleGroup.chest, MuscleGroup.abs], EquipmentType.bodyweight);

  final String label;
  final List<MuscleGroup> muscleGroups;
  final EquipmentType equipmentType;

  const Exercise(this.label, this.muscleGroups, this.equipmentType);

  static const _available = {
  Exercise.bicepCurls,
  Exercise.pushups,
  Exercise.squats,
};

bool get isAvailable => _available.contains(this);

  String get description =>
      isAvailable ? 'Beide Arme, unabhängig gezählt' : 'Bald verfügbar';
}

extension MuscleGroupLabel on MuscleGroup {
  String get label => switch (this) {
        MuscleGroup.biceps => 'Bizeps',
        MuscleGroup.triceps => 'Trizeps',
        MuscleGroup.chest => 'Brust',
        MuscleGroup.back => 'Rücken',
        MuscleGroup.shoulders => 'Schultern',
        MuscleGroup.abs => 'Bauch',
        MuscleGroup.frontThigh => 'Oberschenkel vorne',
        MuscleGroup.backThigh => 'Oberschenkel hinten',
        MuscleGroup.glutes => 'Gesäß',
        MuscleGroup.calves => 'Waden',
      };
}

