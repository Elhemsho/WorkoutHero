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
        'Handy hochkant auf Hüfthöhe, frontal vor dir, ca. 2 m Abstand. Beide Arme von Schulter bis Hand im Bild. Jeder Arm wird einzeln gezählt.',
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
        'Stell dich seitlich zur Kamera, ca. 2 m Abstand. Der Arm, der zur Kamera zeigt, muss von Schulter bis Hand sichtbar sein, auch oben über dem Kopf.',
  ),
  Exercise.pushups: const ExerciseInfo(
  howTo:
      'Körper in einer geraden Linie halten, Brust bis knapp über den Boden absenken, dann kraftvoll hochdrücken.',
  equipmentNote: null,
  positioningTip:
      'Handy frontal vor dir auf den Boden stellen, ca. 1–1,5 m Abstand. Schultern, Ellbogen und Hände müssen im Bild sein. Ein Rep zählt, wenn die Arme deutlich gebeugt und wieder gestreckt sind.',
),
  Exercise.benchPress: const ExerciseInfo(
    howTo:
        'Rückenlage auf der Bank, Hantel kontrolliert zur Brust absenken, dann nach oben drücken bis die Arme fast gestreckt sind.',
    equipmentNote: 'Langhantel mit Bank, oder Kurzhanteln.',
    positioningTip:
        'Handy seitlich neben die Bank auf Brusthöhe, ca. 2 m Abstand. Der Arm zur Kamera muss von Schulter bis Hand sichtbar sein.',
  ),
  Exercise.chestFly: const ExerciseInfo(
    howTo:
        'Arme mit leicht gebeugten Ellbogen seitlich öffnen und wieder vor der Brust zusammenführen.',
    equipmentNote: 'Kabelzug-Maschine oder Butterfly-Maschine.',
    positioningTip: 'Frontal zur Kamera, ca. 2 m Abstand, Oberkörper und beide ausgebreiteten Arme komplett im Bild. Arme weit öffnen und vor der Brust zusammenführen.',
  ),
  Exercise.pullUps: const ExerciseInfo(
    howTo:
        'Am Klimmzugstab hängen, Körper hochziehen bis das Kinn über der Stange ist, dann kontrolliert absenken.',
    equipmentNote: null,
    positioningTip:
        'Handy frontal vor die Stange auf den Boden stellen, leicht nach oben gekippt, ca. 2–3 m Abstand. Oberkörper und Arme bis zu den Händen an der Stange im Bild.',
  ),
  Exercise.latPulldown: const ExerciseInfo(
    howTo:
        'Griff von oben zur Brust ziehen, Schulterblätter zusammenziehen, dann kontrolliert zurückführen.',
    equipmentNote: 'Lat-Zug-Maschine mit Kabelzug.',
    positioningTip: 'Handy frontal vor dir auf Brusthöhe, ca. 2 m Abstand. Oberkörper und Arme bis zum Griff oben im Bild.',
  ),
  Exercise.barbellRow: const ExerciseInfo(
    howTo:
        'Oberkörper vorgebeugt, Langhantel zum Bauch ziehen, Ellbogen nah am Körper führen.',
    equipmentNote: 'Langhantel.',
    positioningTip: 'Stell dich seitlich zur Kamera, ca. 2 m Abstand, Handy auf Hüfthöhe. Oberkörper und der Arm zur Kamera müssen sichtbar sein.',
  ),
  Exercise.deadlift: const ExerciseInfo(
    howTo:
        'Rücken gerade halten, Hantel vom Boden durch Strecken der Hüfte und Knie hochziehen.',
    equipmentNote: 'Langhantel.',
    positioningTip:
        'Stell dich seitlich zur Kamera, ca. 2,5–3 m Abstand. Ganzer Körper von Schulter bis Knie im Bild. Gezählt wird die Hüftbewegung.',
  ),
  Exercise.squats: const ExerciseInfo(
    howTo:
        'Füße schulterbreit, Hüfte nach hinten unten absenken bis Oberschenkel parallel zum Boden, dann hochdrücken.',
    equipmentNote: 'Optional: Langhantel oder Kurzhanteln für Zusatzgewicht.',
    positioningTip:
        'Stell dich seitlich zur Kamera, ca. 2,5 m Abstand, Handy auf Hüfthöhe. Hüfte, Knie und Füße müssen im Bild sein. Frontal funktioniert die Erkennung nicht.',
  ),
  Exercise.legPress: const ExerciseInfo(
    howTo:
        'Füße auf der Plattform, Beine strecken, dann kontrolliert wieder beugen.',
    equipmentNote: 'Beinpresse-Maschine.',
    positioningTip: 'Handy seitlich neben die Maschine, ca. 2 m Abstand. Hüfte, Knie und Füße im Bild.',
  ),
  Exercise.legExtension: const ExerciseInfo(
    howTo:
        'Unterschenkel gegen den Widerstand strecken, dann kontrolliert absenken.',
    equipmentNote: 'Beinstrecker-Maschine.',
    positioningTip: 'Handy seitlich neben die Maschine, ca. 2 m Abstand. Oberschenkel, Knie und Unterschenkel im Bild. Ein Rep zählt beim Zurückgehen in die Startposition.',
  ),
  Exercise.legCurl: const ExerciseInfo(
    howTo:
        'Unterschenkel gegen den Widerstand zum Gesäß beugen, dann kontrolliert strecken.',
    equipmentNote: 'Beinbeuger-Maschine.',
    positioningTip: 'Handy seitlich neben die Maschine, ca. 2 m Abstand. Hüfte, Knie und Füße im Bild.',
  ),
  Exercise.calfRaise: const ExerciseInfo(
    howTo: 'Auf die Fußballen stellen, Fersen anheben, dann absenken.',
    equipmentNote: 'Optional: Kurzhanteln oder Wadenmaschine.',
    positioningTip: 'Handy seitlich auf den Boden, ca. 1,5 m Abstand. Knie, Knöchel und Fußspitze müssen gut sichtbar sein. Die Bewegung ist klein, daher langsam und vollständig ausführen.',
  ),
  Exercise.gluteBridge: const ExerciseInfo(
    howTo:
        'Rückenlage, Füße aufgestellt, Hüfte nach oben drücken bis Körper eine Linie bildet, dann absenken.',
    equipmentNote: null,
    positioningTip: 'Handy seitlich auf den Boden, ca. 2 m Abstand. Schultern, Hüfte und Knie im Bild. Ein Rep zählt beim Absenken der Hüfte.',
  ),
  Exercise.shoulderPress: const ExerciseInfo(
    howTo:
        'Hanteln auf Schulterhöhe starten, nach oben über den Kopf drücken, dann kontrolliert absenken.',
    equipmentNote: 'Kurzhanteln oder Langhantel.',
    positioningTip: 'Frontal zur Kamera, ca. 2 m Abstand, Handy auf Brusthöhe. Arme müssen auch gestreckt über dem Kopf komplett im Bild sein.',
  ),
  Exercise.overheadPress: const ExerciseInfo(
    howTo:
        'Langhantel von Schulterhöhe über den Kopf drücken, Arme fast strecken, dann absenken.',
    equipmentNote: 'Langhantel.',
    positioningTip: 'Frontal zur Kamera, ca. 2 m Abstand, Handy auf Brusthöhe. Arme und Hantel müssen auch über dem Kopf komplett im Bild sein.',
  ),
  Exercise.dips: const ExerciseInfo(
    howTo:
        'An Barren oder Bank abstützen, Körper absenken bis Ellbogen ca. 90°, dann hochdrücken.',
    equipmentNote: 'Optional: Zusatzgewicht per Gewichtsgurt.',
    positioningTip: 'Seitlich zur Kamera, ca. 2 m Abstand. Schulter, Ellbogen und Hand der Kamera-Seite im Bild.',
  ),
  Exercise.plank: const ExerciseInfo(
    howTo:
        'Unterarmstütz, Körper von Kopf bis Ferse in einer geraden Linie halten, Position über die Zeit halten.',
    equipmentNote: null,
    positioningTip: 'Für den Unterarmstütz gibt es noch kein automatisches Zählen. Beende den Satz selbst und trag die Werte danach ein.',
  ),
  Exercise.mountainClimbers: const ExerciseInfo(
    howTo:
        'Aus dem Liegestütz die Knie abwechselnd schnell zur Brust ziehen.',
    equipmentNote: null,
    positioningTip: 'Handy seitlich auf den Boden, ca. 2 m Abstand. Ganzer Körper von Schulter bis Füße im Bild. Jedes Knie wird einzeln gezählt.',
  ),
  Exercise.burpees: const ExerciseInfo(
    howTo:
        'Aus dem Stand in die Liegestützposition fallen, Liegestütz, dann explosiv hochspringen.',
    equipmentNote: null,
    positioningTip:
        'Für Burpees gibt es noch kein automatisches Zählen. Beende den Satz selbst und trag deine Reps danach ein.',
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