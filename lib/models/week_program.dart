class WeekProgram {
  final int weekNumber;
  final int totalWeeks;
  final List<String> objectives;
  final int series;
  final String repetitions;
  final String tempo;
  final String rest;
  final String workload;
  final double tetThreshold;
  final int sessionsPerWeek;

  const WeekProgram({
    required this.weekNumber,
    required this.totalWeeks,
    required this.objectives,
    required this.series,
    required this.repetitions,
    required this.tempo,
    required this.rest,
    required this.workload,
    required this.tetThreshold,
    required this.sessionsPerWeek,
  });

  // Protocole Stade Cognitif - 6 semaines
  static List<WeekProgram> getCognitiveStageProgram() {
    return [
      // Semaine 1
      WeekProgram(
        weekNumber: 1,
        totalWeeks: 6,
        objectives: [
          'Maîtriser la descente contrôlée',
          'Atteindre la profondeur parallèle',
          'Éviter le valgus du genou',
        ],
        series: 2,
        repetitions: '6-8',
        tempo: '4-2-4',
        rest: '2 min',
        workload: 'Focus technique - Poids de corps uniquement',
        tetThreshold: 25.0,
        sessionsPerWeek: 3,
      ),

      // Semaine 2
      WeekProgram(
        weekNumber: 2,
        totalWeeks: 6,
        objectives: [
          'Stabilité des talons au sol',
          'Contrôle de la colonne lombaire',
          'Maintenir la profondeur',
        ],
        series: 3,
        repetitions: '8',
        tempo: '4-2-3',
        rest: '90 sec',
        workload: 'Focus technique - Poids de corps uniquement',
        tetThreshold: 25.0,
        sessionsPerWeek: 3,
      ),

      // Semaine 3
      WeekProgram(
        weekNumber: 3,
        totalWeeks: 6,
        objectives: [
          'Trajectoire verticale du centre de masse',
          'Profondeur constante sur toutes les reps',
          'Réduire l\'inclinaison du tronc',
        ],
        series: 3,
        repetitions: '8-10',
        tempo: '3-2-3',
        rest: '90 sec',
        workload: 'Focus technique - Poids de corps uniquement',
        tetThreshold: 25.0,
        sessionsPerWeek: 3,
      ),

      // Semaine 4
      WeekProgram(
        weekNumber: 4,
        totalWeeks: 6,
        objectives: [
          'Coordination complète du mouvement',
          'Contrôle de la translation du genou',
          'Fluidité de l\'exécution',
        ],
        series: 3,
        repetitions: '10',
        tempo: '3-1-3',
        rest: '90 sec',
        workload: 'Focus technique - Poids de corps uniquement',
        tetThreshold: 25.0,
        sessionsPerWeek: 3,
      ),

      // Semaine 5
      WeekProgram(
        weekNumber: 5,
        totalWeeks: 6,
        objectives: [
          'Automatisation du pattern moteur',
          'Maintien de la technique sous fatigue',
          'Préparation au stade associatif',
        ],
        series: 3,
        repetitions: '10',
        tempo: '3-1-3',
        rest: '75 sec',
        workload: 'Focus technique - Poids de corps uniquement',
        tetThreshold: 25.0,
        sessionsPerWeek: 3,
      ),

      // Semaine 6
      WeekProgram(
        weekNumber: 6,
        totalWeeks: 6,
        objectives: [
          'Validation du stade cognitif',
          'TET% ≤ 25% sur 3 séances consécutives',
          'Prêt pour le stade associatif',
        ],
        series: 3,
        repetitions: '10-12',
        tempo: '3-1-2',
        rest: '75 sec',
        workload: 'Focus technique - Poids de corps uniquement',
        tetThreshold: 25.0,
        sessionsPerWeek: 3,
      ),
    ];
  }

  Map<String, dynamic> toJson() {
    return {
      'weekNumber': weekNumber,
      'totalWeeks': totalWeeks,
      'objectives': objectives,
      'series': series,
      'repetitions': repetitions,
      'tempo': tempo,
      'rest': rest,
      'workload': workload,
      'tetThreshold': tetThreshold,
      'sessionsPerWeek': sessionsPerWeek,
    };
  }

  factory WeekProgram.fromJson(Map<String, dynamic> json) {
    return WeekProgram(
      weekNumber: json['weekNumber'] as int,
      totalWeeks: json['totalWeeks'] as int,
      objectives: List<String>.from(json['objectives'] as List),
      series: json['series'] as int,
      repetitions: json['repetitions'] as String,
      tempo: json['tempo'] as String,
      rest: json['rest'] as String,
      workload: json['workload'] as String,
      tetThreshold: (json['tetThreshold'] as num).toDouble(),
      sessionsPerWeek: json['sessionsPerWeek'] as int,
    );
  }
}
