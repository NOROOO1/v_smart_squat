import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/week_program.dart';

class LearningService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Calcule le TET% basé sur les erreurs détectées
  /// Formule: TET% = (Nombre d'erreurs / Total répétitions) × 100
  double calculateTET({
    required int errorsDetected,
    required int totalRepetitions,
  }) {
    if (totalRepetitions == 0) return 0.0;
    return (errorsDetected / totalRepetitions) * 100;
  }

  /// Sauvegarde une séance d'apprentissage dans Supabase
  Future<void> saveLearningSession({
    required String userId,
    required int weekNumber,
    required int sessionNumber,
    required int series,
    required int repetitions,
    required int errorsDetected,
    required List<String> objectives,
    String? tempo,
    String? rest,
  }) async {
    final tetPercentage = calculateTET(
      errorsDetected: errorsDetected,
      totalRepetitions: repetitions,
    );

    await _supabase.from('learning_sessions').insert({
      'user_id': userId,
      'week_number': weekNumber,
      'session_number': sessionNumber,
      'series': series,
      'repetitions': repetitions,
      'errors_detected': errorsDetected,
      'tet_percentage': tetPercentage,
      'objectives': objectives,
      'tempo': tempo,
      'rest': rest,
      'completed_at': DateTime.now().toIso8601String(),
    });

    // Mettre à jour la progression de l'utilisateur
    await _updateUserProgress(
      userId: userId,
      weekNumber: weekNumber,
      sessionNumber: sessionNumber,
      tetPercentage: tetPercentage,
    );
  }

  /// Met à jour la progression de l'utilisateur
  Future<void> _updateUserProgress({
    required String userId,
    required int weekNumber,
    required int sessionNumber,
    required double tetPercentage,
  }) async {
    // Récupérer la progression actuelle
    final progress = await _supabase
        .from('user_learning_progress')
        .select()
        .eq('user_id', userId)
        .maybeSingle();

    final totalCompleted =
        (progress?['total_sessions_completed'] as int? ?? 0) + 1;
    final avgTet = await getAverageTET(userId);

    if (progress == null) {
      // Créer une nouvelle entrée
      await _supabase.from('user_learning_progress').insert({
        'user_id': userId,
        'current_week': weekNumber,
        'current_session': sessionNumber + 1,
        'total_sessions_completed': 1,
        'average_tet': tetPercentage,
        'stage': 'cognitive',
        'last_session_date': DateTime.now().toIso8601String(),
      });
    } else {
      // Mettre à jour l'entrée existante
      await _supabase.from('user_learning_progress').update({
        'current_week': weekNumber,
        'current_session': sessionNumber + 1,
        'total_sessions_completed': totalCompleted,
        'average_tet': avgTet,
        'last_session_date': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('user_id', userId);
    }
  }

  /// Récupère le TET% moyen de l'utilisateur
  Future<double> getAverageTET(String userId) async {
    final result = await _supabase
        .rpc('calculate_average_tet', params: {'p_user_id': userId});

    if (result == null) return 0.0;
    return (result as num).toDouble();
  }

  /// Récupère le dernier TET% de l'utilisateur
  Future<double> getLatestTET(String userId) async {
    final result =
        await _supabase.rpc('get_latest_tet', params: {'p_user_id': userId});

    if (result == null) return 0.0;
    return (result as num).toDouble();
  }

  /// Récupère toutes les séances d'une semaine spécifique
  Future<List<Map<String, dynamic>>> getWeekSessions({
    required String userId,
    required int weekNumber,
  }) async {
    final sessions = await _supabase
        .from('learning_sessions')
        .select()
        .eq('user_id', userId)
        .eq('week_number', weekNumber)
        .order('session_number', ascending: true);

    return List<Map<String, dynamic>>.from(sessions);
  }

  /// Récupère la progression de l'utilisateur
  Future<Map<String, dynamic>?> getUserProgress(String userId) async {
    final progress = await _supabase
        .from('user_learning_progress')
        .select()
        .eq('user_id', userId)
        .maybeSingle();

    return progress;
  }

  /// Récupère les données TET% pour le graphique du dashboard
  Future<List<Map<String, dynamic>>> getTETHistory({
    required String userId,
    int limit = 10,
  }) async {
    final sessions = await _supabase
        .from('learning_sessions')
        .select('created_at, tet_percentage, week_number')
        .eq('user_id', userId)
        .order('created_at', ascending: true)
        .limit(limit);

    return List<Map<String, dynamic>>.from(sessions);
  }

  /// Met à jour les objectifs d'une semaine
  Future<void> updateObjectives({
    required String userId,
    required int weekNumber,
    required List<String> objectives,
  }) async {
    // Récupérer la dernière séance de cette semaine
    final lastSession = await _supabase
        .from('learning_sessions')
        .select()
        .eq('user_id', userId)
        .eq('week_number', weekNumber)
        .order('session_number', ascending: false)
        .limit(1)
        .maybeSingle();

    if (lastSession != null) {
      await _supabase
          .from('learning_sessions')
          .update({'objectives': objectives}).eq('id', lastSession['id']);
    }
  }
}
