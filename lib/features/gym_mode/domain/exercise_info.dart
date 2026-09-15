import 'exercise.dart';

class ExerciseInfo {
  final String howTo;
  final String? equipmentNote;
  final String positioningTip;
  final List<String> demoImages;

  const ExerciseInfo({
    required this.howTo,
    this.equipmentNote,
    required this.positioningTip,
    this.demoImages = const [],
  });
}

final Map<Exercise, ExerciseInfo> exerciseInfoMap = {
  Exercise.bicepCurls: const ExerciseInfo(
    howTo:
        'Oberarm ruhig am Körper halten, Unterarm zur Schulter beugen, dann langsam wieder strecken. Kein Schwung aus den Schultern.',
    equipmentNote: 'Kurzhanteln (eine pro Hand) oder eine Langhantel.',
    positioningTip:
        'Steh frontal zur Kamera, etwa 1,5–2m Abstand, sodass beide Arme von Schulter bis Hand sichtbar sind.',
    demoImages: [
    'assets/exercise_images/icon.png',
    'assets/exercise_images/WorkoutHero_Icon.png',
  ],
  ),
  Exercise.tricepExtension: const ExerciseInfo(
    howTo:
        'Oberarm senkrecht neben dem Kopf halten, Unterarm hinter dem Kopf absenken und wieder strecken.',
    equipmentNote: 'Eine Kurzhantel oder ein Kabelzug-Griff.',
    positioningTip:
        'Frontal zur Kamera stehen, Oberkörper und Arme müssen komplett sichtbar sein.',
  ),
  Exercise.pushups: const ExerciseInfo(
  howTo:
      'Körper in einer geraden Linie halten, Brust bis knapp über den Boden absenken, dann kraftvoll hochdrücken.',
  equipmentNote: null,
  positioningTip:
      'Stell dich frontal zur Kamera (Handy hochkant vor dir aufstellen), Arme und Oberkörper müssen sichtbar sein. Getrackt werden nur die Arme, du brauchst also keinen großen Abstand.',
),
  Exercise.benchPress: const ExerciseInfo(
    howTo:
        'Rückenlage auf der Bank, Hantel kontrolliert zur Brust absenken, dann nach oben drücken bis die Arme fast gestreckt sind.',
    equipmentNote: 'Langhantel mit Bank, oder Kurzhanteln.',
    positioningTip:
        'Handy seitlich neben der Bank positionieren, sodass Arm und Hantel-Bewegung komplett sichtbar sind.',
  ),
  Exercise.chestFly: const ExerciseInfo(
    howTo:
        'Arme mit leicht gebeugten Ellbogen seitlich öffnen und wieder vor der Brust zusammenführen.',
    equipmentNote: 'Kabelzug-Maschine oder Butterfly-Maschine.',
    positioningTip: 'Frontal zur Kamera, Oberkörper und beide Arme sichtbar.',
  ),
  Exercise.pullUps: const ExerciseInfo(
    howTo:
        'Am Klimmzugstab hängen, Körper hochziehen bis das Kinn über der Stange ist, dann kontrolliert absenken.',
    equipmentNote: null,
    positioningTip:
        'Kamera frontal oder leicht seitlich unterhalb der Stange positionieren, ganzer Körper muss sichtbar sein.',
  ),
  Exercise.latPulldown: const ExerciseInfo(
    howTo:
        'Griff von oben zur Brust ziehen, Schulterblätter zusammenziehen, dann kontrolliert zurückführen.',
    equipmentNote: 'Lat-Zug-Maschine mit Kabelzug.',
    positioningTip: 'Seitlich zur Kamera sitzen, Oberkörper und Arme sichtbar.',
  ),
  Exercise.barbellRow: const ExerciseInfo(
    howTo:
        'Oberkörper vorgebeugt, Langhantel zum Bauch ziehen, Ellbogen nah am Körper führen.',
    equipmentNote: 'Langhantel.',
    positioningTip: 'Seitlich zur Kamera stehen, ganzer Oberkörper sichtbar.',
  ),
  Exercise.deadlift: const ExerciseInfo(
    howTo:
        'Rücken gerade halten, Hantel vom Boden durch Strecken der Hüfte und Knie hochziehen.',
    equipmentNote: 'Langhantel.',
    positioningTip:
        'Seitlich zur Kamera stehen, ganzer Körper von Kopf bis Fuß muss sichtbar sein.',
  ),
  Exercise.squats: const ExerciseInfo(
    howTo:
        'Füße schulterbreit, Hüfte nach hinten unten absenken bis Oberschenkel parallel zum Boden, dann hochdrücken.',
    equipmentNote: 'Optional: Langhantel oder Kurzhanteln für Zusatzgewicht.',
    positioningTip:
        'Wichtig: die Erkennung funktioniert aktuell nur, wenn du dich seitlich zur Kamera hinstellst, nicht frontal.',
  ),
  Exercise.legPress: const ExerciseInfo(
    howTo:
        'Füße auf der Plattform, Beine strecken, dann kontrolliert wieder beugen.',
    equipmentNote: 'Beinpresse-Maschine.',
    positioningTip: 'Seitlich zur Maschine, Beine komplett im Bild.',
  ),
  Exercise.legExtension: const ExerciseInfo(
    howTo:
        'Unterschenkel gegen den Widerstand strecken, dann kontrolliert absenken.',
    equipmentNote: 'Beinstrecker-Maschine.',
    positioningTip: 'Seitlich zur Maschine, Beine sichtbar.',
  ),
  Exercise.legCurl: const ExerciseInfo(
    howTo:
        'Unterschenkel gegen den Widerstand zum Gesäß beugen, dann kontrolliert strecken.',
    equipmentNote: 'Beinbeuger-Maschine.',
    positioningTip: 'Seitlich zur Maschine, Beine sichtbar.',
  ),
  Exercise.calfRaise: const ExerciseInfo(
    howTo: 'Auf die Fußballen stellen, Fersen anheben, dann absenken.',
    equipmentNote: 'Optional: Kurzhanteln oder Wadenmaschine.',
    positioningTip: 'Seitlich zur Kamera, Beine und Füße sichtbar.',
  ),
  Exercise.gluteBridge: const ExerciseInfo(
    howTo:
        'Rückenlage, Füße aufgestellt, Hüfte nach oben drücken bis Körper eine Linie bildet, dann absenken.',
    equipmentNote: null,
    positioningTip: 'Seitlich zur Kamera liegen, ganzer Körper sichtbar.',
  ),
  Exercise.shoulderPress: const ExerciseInfo(
    howTo:
        'Hanteln auf Schulterhöhe starten, nach oben über den Kopf drücken, dann kontrolliert absenken.',
    equipmentNote: 'Kurzhanteln oder Langhantel.',
    positioningTip: 'Frontal zur Kamera, Oberkörper und Arme sichtbar.',
  ),
  Exercise.overheadPress: const ExerciseInfo(
    howTo:
        'Langhantel von Schulterhöhe über den Kopf drücken, Arme fast strecken, dann absenken.',
    equipmentNote: 'Langhantel.',
    positioningTip: 'Frontal zur Kamera, Oberkörper und Arme sichtbar.',
  ),
  Exercise.dips: const ExerciseInfo(
    howTo:
        'An Barren oder Bank abstützen, Körper absenken bis Ellbogen ca. 90°, dann hochdrücken.',
    equipmentNote: 'Optional: Zusatzgewicht per Gewichtsgurt.',
    positioningTip: 'Seitlich zur Kamera, Oberkörper und Arme sichtbar.',
  ),
  Exercise.plank: const ExerciseInfo(
    howTo:
        'Unterarmstütz, Körper von Kopf bis Ferse in einer geraden Linie halten, Position über die Zeit halten.',
    equipmentNote: null,
    positioningTip: 'Seitlich zur Kamera, ganzer Körper sichtbar.',
  ),
  Exercise.mountainClimbers: const ExerciseInfo(
    howTo:
        'Aus dem Liegestütz die Knie abwechselnd schnell zur Brust ziehen.',
    equipmentNote: null,
    positioningTip: 'Seitlich zur Kamera, ganzer Körper sichtbar.',
  ),
  Exercise.burpees: const ExerciseInfo(
    howTo:
        'Aus dem Stand in die Liegestützposition fallen, Liegestütz, dann explosiv hochspringen.',
    equipmentNote: null,
    positioningTip:
        'Frontal zur Kamera mit ausreichend Abstand, damit die ganze Bewegung inklusive Sprung sichtbar ist.',
  ),
};

ExerciseInfo infoFor(Exercise exercise) =>
    exerciseInfoMap[exercise] ??
    const ExerciseInfo(
      howTo:
          'Führe die Übung in einer kontrollierten Bewegung aus, ohne Schwung zu holen.',
      equipmentNote: null,
      positioningTip:
          'Stell das Handy so auf, dass dein ganzer Körper bzw. die relevanten Körperteile sichtbar sind.',
    );