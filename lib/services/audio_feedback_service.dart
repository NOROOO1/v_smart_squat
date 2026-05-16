import 'package:flutter_tts/flutter_tts.dart';

class AudioFeedbackService {
  final FlutterTts _flutterTts = FlutterTts();
  DateTime? _lastFeedbackTime;
  String? _lastFeedbackMessage;

  // Minimum delay between same feedback messages (in seconds)
  static const int _minDelayBetweenSameFeedback = 3;

  AudioFeedbackService() {
    _initializeTts();
  }

  Future<void> _initializeTts() async {
    await _flutterTts.setLanguage('fr-FR');
    await _flutterTts.setSpeechRate(0.5); // Vitesse normale
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);
  }

  /// Donne un feedback audio pour le positionnement (calibration)
  Future<void> speakPositioningFeedback(double positionScore) async {
    String message;

    if (positionScore < 50) {
      message = "Reculez pour voir votre corps entier";
    } else if (positionScore < 80) {
      message = "Presque bien positionné, ajustez légèrement";
    } else {
      message = "Parfait ! Vous êtes bien positionné";
    }

    await _speakIfAllowed(message);
  }

  /// Donne un feedback audio pour les erreurs de squat (E1-E6)
  Future<void> speakErrorFeedback(String errorCode) async {
    final messages = {
      'E1': "Attention, flexion lombaire excessive",
      'E2': "Gardez les talons au sol",
      'E3': "Redressez le tronc",
      'E4': "Descendez plus bas",
      'E5': "Contrôlez la position du genou",
      'E6': "Restez vertical",
    };

    final message = messages[errorCode];
    if (message != null) {
      await _speakIfAllowed(message);
    }
  }

  /// Méthode simpliée pour feedback rapide (texte + volume optionnel)
  Future<void> speakFeedback(String text, [int volume = 100]) async {
    await _speakIfAllowed(text);
  }

  /// Parle seulement si le délai minimum est respecté
  Future<void> _speakIfAllowed(String message) async {
    final now = DateTime.now();

    // Vérifier si c'est le même message et si le délai est respecté
    if (_lastFeedbackMessage == message && _lastFeedbackTime != null) {
      final timeSinceLastFeedback =
          now.difference(_lastFeedbackTime!).inSeconds;
      if (timeSinceLastFeedback < _minDelayBetweenSameFeedback) {
        return; // Ne pas répéter le même message trop rapidement
      }
    }

    await _flutterTts.speak(message);
    _lastFeedbackTime = now;
    _lastFeedbackMessage = message;
  }

  /// Arrête le feedback audio en cours
  Future<void> stop() async {
    await _flutterTts.stop();
  }

  /// Libère les ressources
  void dispose() {
    _flutterTts.stop();
  }
}
