# 🔊 Audio Feedback System - Documentation

## Vue d'ensemble

Le système de feedback audio utilise **Flutter TTS** (Text-to-Speech) pour fournir des instructions vocales en temps réel pendant les sessions d'apprentissage du squat.

## Architecture

```
lib/services/audio_feedback_service.dart
├── AudioFeedbackService (classe principale)
│   ├── speakPositioningFeedback() - Feedback calibration
│   ├── speakErrorFeedback() - Feedback erreurs E1-E6
│   └── _speakIfAllowed() - Gestion anti-spam
```

## Configuration

### Initialisation

```dart
final AudioFeedbackService _audioService = AudioFeedbackService();
```

Le service s'initialise automatiquement avec :
- **Langue** : Français (fr-FR)
- **Vitesse** : 0.5 (normale)
- **Volume** : 1.0 (maximum)
- **Pitch** : 1.0 (normal)

## Utilisation

### 1. Feedback de Positionnement (Calibration)

Utilisé dans `CalibrationScreen` pour guider l'utilisateur :

```dart
await _audioService.speakPositioningFeedback(positionScore);
```

**Messages selon le score :**

| Score | Message |
|-------|---------|
| < 50% | "Reculez pour voir votre corps entier" |
| 50-79% | "Presque bien positionné, ajustez légèrement" |
| ≥ 80% | "Parfait ! Vous êtes bien positionné" |

### 2. Feedback d'Erreurs (Analyse Temps Réel)

Utilisé dans `LiveAnalysisScreen` pour corriger les erreurs :

```dart
await _audioService.speakErrorFeedback('E1');
```

**Messages par code d'erreur :**

| Code | Erreur | Message Audio |
|------|--------|---------------|
| E1 | Flexion lombaire excessive | "Attention, flexion lombaire excessive" |
| E2 | Talons décollés | "Gardez les talons au sol" |
| E3 | Inclinaison tronc | "Redressez le tronc" |
| E4 | Profondeur insuffisante | "Descendez plus bas" |
| E5 | Genou dépasse orteil | "Contrôlez la position du genou" |
| E6 | Trajectoire non verticale | "Restez vertical" |

## Système Anti-Spam

Le service implémente un **délai minimum de 3 secondes** entre deux messages identiques pour éviter la répétition excessive.

### Logique

```dart
if (_lastFeedbackMessage == message && _lastFeedbackTime != null) {
  final timeSinceLastFeedback = now.difference(_lastFeedbackTime!).inSeconds;
  if (timeSinceLastFeedback < 3) {
    return; // Ne pas répéter
  }
}
```

## Gestion du Cycle de Vie

### Arrêter le feedback

```dart
await _audioService.stop();
```

### Libérer les ressources

```dart
_audioService.dispose();
```

**Important** : Toujours appeler `dispose()` dans le `dispose()` du widget.

## Exemple Complet

```dart
class MySquatScreen extends StatefulWidget {
  @override
  State<MySquatScreen> createState() => _MySquatScreenState();
}

class _MySquatScreenState extends State<MySquatScreen> {
  final AudioFeedbackService _audioService = AudioFeedbackService();
  
  void _onErrorDetected(String errorCode) {
    _audioService.speakErrorFeedback(errorCode);
  }
  
  @override
  void dispose() {
    _audioService.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    // ... UI
  }
}
```

## Support Multilingue (Futur)

Pour ajouter une langue :

```dart
// Dans _initializeTts()
await _flutterTts.setLanguage('en-US'); // Anglais
await _flutterTts.setLanguage('ar-MA'); // Arabe
```

**Messages à traduire :**

```dart
final messages = {
  'fr': {
    'E1': "Attention, flexion lombaire excessive",
    // ...
  },
  'en': {
    'E1': "Warning, excessive lumbar flexion",
    // ...
  },
};
```

## Dépendances

```yaml
dependencies:
  flutter_tts: ^3.8.0
```

## Permissions

### Android

Aucune permission spéciale requise (TTS utilise le moteur système).

### iOS

Ajouter dans `Info.plist` :

```xml
<key>NSSpeechRecognitionUsageDescription</key>
<string>L'application utilise la synthèse vocale pour le feedback</string>
```

## Tests

### Test Manuel

1. Lancer l'application
2. Naviguer vers `CalibrationScreen`
3. Vérifier les messages audio selon le positionnement
4. Passer à `LiveAnalysisScreen`
5. Vérifier les messages d'erreur

### Test Unitaire (À implémenter)

```dart
test('Audio feedback respects 3-second delay', () async {
  final service = AudioFeedbackService();
  
  await service.speakErrorFeedback('E1');
  await Future.delayed(Duration(seconds: 1));
  await service.speakErrorFeedback('E1'); // Ne devrait pas parler
  
  // Vérifier qu'un seul message a été envoyé
});
```

## Troubleshooting

### Le TTS ne fonctionne pas

1. **Vérifier le volume du téléphone**
2. **Vérifier que le moteur TTS est installé** :
   - Android : Paramètres → Langue et saisie → Synthèse vocale
   - iOS : Paramètres → Accessibilité → Contenu énoncé

### Le feedback est trop rapide/lent

Ajuster `setSpeechRate()` :

```dart
await _flutterTts.setSpeechRate(0.3); // Plus lent
await _flutterTts.setSpeechRate(0.7); // Plus rapide
```

### Messages en double

Vérifier que `dispose()` est bien appelé pour éviter les instances multiples.

## Roadmap

- [ ] Support multilingue (EN, AR)
- [ ] Personnalisation voix (homme/femme)
- [ ] Feedback audio positif ("Bonne répétition !")
- [ ] Statistiques vocales en fin de session
- [ ] Mode silencieux avec vibrations

## Références

- [Flutter TTS Documentation](https://pub.dev/packages/flutter_tts)
- [Protocole Squat Vue Sagittale](instructions/Squat_VueSagittale_16_40.md)
- [OPTIMAL Theory (Wulf & Lewthwaite, 2016)](https://doi.org/10.3758/s13423-015-0999-9)

---

**Version** : 1.0.0  
**Dernière mise à jour** : 2026-05-15  
**Auteur** : Smart Squat Team
