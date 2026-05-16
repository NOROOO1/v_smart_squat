# 📚 Mode Apprentissage - Documentation Complète

## 🎯 Vue d'ensemble

Ce document décrit l'implémentation complète du **Mode Apprentissage** pour l'application Smart Squat, basé sur le protocole scientifique du fichier `Squat_VueSagittale_16_40.md`.

---

## 📋 Table des matières

1. [Architecture générale](#architecture-générale)
2. [Écrans implémentés](#écrans-implémentés)
3. [Services Flutter](#services-flutter)
4. [Modules Python](#modules-python)
5. [Flux utilisateur](#flux-utilisateur)
6. [Intégration MediaPipe](#intégration-mediapipe)
7. [Prochaines étapes](#prochaines-étapes)

---

## 🏗️ Architecture générale

```
┌─────────────────────────────────────────────────────────────┐
│                    SMART SQUAT APP                          │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  ┌──────────────────┐      ┌──────────────────┐           │
│  │  Learning Mode   │──────│  Calibration     │           │
│  │  Screen          │      │  Screen          │           │
│  └──────────────────┘      └──────────────────┘           │
│           │                         │                      │
│           │                         ▼                      │
│           │                ┌──────────────────┐           │
│           │                │  Live Analysis   │           │
│           │                │  Screen          │           │
│           │                └──────────────────┘           │
│           │                         │                      │
│           ▼                         ▼                      │
│  ┌─────────────────────────────────────────┐              │
│  │         SERVICES LAYER                  │              │
│  ├─────────────────────────────────────────┤              │
│  │ • CameraService                         │              │
│  │ • AudioFeedbackService                  │              │
│  │ • PoseDetectionService (TODO)           │              │
│  │ • LearningService (Supabase)            │              │
│  └─────────────────────────────────────────┘              │
│                         │                                  │
│                         ▼                                  │
│  ┌─────────────────────────────────────────┐              │
│  │      PYTHON MEDIAPIPE LAYER             │              │
│  ├─────────────────────────────────────────┤              │
│  │ • squat_analyzer_github.py (PRINCIPAL)  │              │
│  │ • squat_detector.py (Avancé)            │              │
│  │ • pose_analyzer.py (Base)               │              │
│  └─────────────────────────────────────────┘              │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

---

## 📱 Écrans implémentés

### 1. **Learning Mode Screen** (`lib/screens/learning_mode_screen.dart`)

**Objectif**: Écran principal du mode apprentissage avec programme de 28 semaines

**Fonctionnalités**:
- ✅ Affichage de la semaine actuelle (ex: "SEMAINE 1")
- ✅ Objectifs de la semaine définis automatiquement par l'application
- ✅ Paramètres de session (Séries, Répétitions, Tempo, Repos)
- ✅ Section "Focus Technique" avec seuil de réussite
- ✅ Bouton "Démarrer la session" correctement positionné
- ✅ Layout responsive sans overflow

**Corrections appliquées**:
- Ajout de `EdgeInsets.only(right: 15)` pour corriger l'overflow de 15px
- Uniformisation de la taille des cellules de paramètres
- Alignement du rectangle "Focus Technique" avec "Seuil de réussite"

**Navigation**:
```
Learning Mode Screen → [Démarrer] → Calibration Screen
```

---

### 2. **Calibration Screen** (`lib/screens/learning_mode/calibration_screen.dart`)

**Objectif**: Calibration de la position de l'utilisateur devant la caméra

**Fonctionnalités**:
- ✅ Accès caméra arrière en temps réel
- ✅ Vidéo CLAIRE (opacité 100%, pas de transparence)
- ✅ Détection du **hip landmark** avant affichage du score
- ✅ Score de positionnement progressif (0% → 100%)
- ✅ Feedback audio adaptatif toutes les 5-7 secondes
- ✅ Auto-transition à 80% de positionnement
- ✅ Bouton "Skip" en haut à droite pour passer directement
- ✅ Instructions claires: "Reculez jusqu'à ce que votre corps entier soit visible"

**Logique de détection**:
```dart
// Le score n'est affiché QUE si hip landmark détecté
if (_hipLandmarkDetected) {
  // Afficher barre de progression + score
  // Donner feedback audio
  // Auto-transition si >= 80%
}
```

**Feedback audio**:
- < 50%: "Positionnez-vous de profil devant la caméra"
- 50-79%: "Bon positionnement, continuez"
- ≥ 80%: "Parfait ! Vous êtes bien positionné"

**Navigation**:
```
Calibration Screen → [Auto à 80% OU Manuel] → Live Analysis Screen
```

---

### 3. **Live Analysis Screen** (`lib/screens/learning_mode/live_analysis_screen.dart`)

**Objectif**: Analyse en temps réel du squat avec détection d'erreurs

**Fonctionnalités**:
- ✅ Caméra arrière en temps réel (vidéo claire)
- ✅ Affichage des landmarks MediaPipe (TODO: intégration Python)
- ✅ Compteur de répétitions automatique
- ✅ Métriques en temps réel:
  - **Valgus** (angle en degrés)
  - **Profondeur** (OK/NOK)
  - **Symétrie** (pourcentage)
  - **Inclinaison du tronc** (angle en degrés)
- ✅ Bannière d'erreur en rouge avec feedback audio
- ✅ Layout optimisé Samsung S22 (pas de scroll)
- ✅ 3 cellules de métriques de **même taille** (hauteur fixe: 80px)

**Erreurs détectées** (selon protocole sagittal):
```
E1: Flexion lombaire excessive (butt wink)
E2: Talons décollés du sol
E3: Inclinaison du tronc excessive (> 45°)
E4: Profondeur insuffisante (< 90°)
E5: Genou dépasse l'orteil
E6: Trajectoire non verticale
```

**Layout**:
```
┌─────────────────────────────────┐
│  TopAppBar (70px)               │
├─────────────────────────────────┤
│                                 │
│  Camera View (~50%)             │
│  + Landmarks overlay            │
│  + Répétitions (top-left)       │
│  + Inclinaison (top-right)      │
│  + Bannière erreur (bottom)     │
│                                 │
├─────────────────────────────────┤
│  Metrics Grid (25%)             │
│  [Valgus] [Profondeur] [Symétrie]│
│  (hauteur fixe: 80px chacune)   │
├─────────────────────────────────┤
│  Stop Button (70px)             │
└─────────────────────────────────┘
```

**Navigation**:
```
Live Analysis Screen → [Arrêter] → Dialog → Retour Learning Mode
```

---

## 🛠️ Services Flutter

### 1. **CameraService** (`lib/services/camera_service.dart`)

**Responsabilité**: Gestion de la caméra arrière

```dart
class CameraService {
  CameraController? controller;
  
  Future<bool> initializeCamera() async {
    // Demande permission
    // Initialise caméra arrière
    // Retourne true si succès
  }
  
  void dispose() {
    controller?.dispose();
  }
}
```

**Utilisation**:
```dart
final _cameraService = CameraService();
await _cameraService.initializeCamera();
CameraPreview(_cameraService.controller!)
```

---

### 2. **AudioFeedbackService** (`lib/services/audio_feedback_service.dart`)

**Responsabilité**: Feedback audio en temps réel (Text-to-Speech)

```dart
class AudioFeedbackService {
  final FlutterTts _tts = FlutterTts();
  
  // Feedback de positionnement (calibration)
  Future<void> speakPositioningFeedback(double score);
  
  // Feedback d'erreur (analyse live)
  Future<void> speakErrorFeedback(String errorCode);
  
  // Arrêter le TTS
  Future<void> stop();
}
```

**Messages audio**:
```dart
// Calibration
score < 50  → "Positionnez-vous de profil devant la caméra"
score < 80  → "Bon positionnement, continuez"
score >= 80 → "Parfait ! Vous êtes bien positionné"

// Erreurs
E1 → "Attention, flexion lombaire excessive"
E2 → "Gardez les talons au sol"
E3 → "Redressez le tronc"
E4 → "Descendez plus profondément"
E5 → "Le genou ne doit pas dépasser l'orteil"
E6 → "Gardez une trajectoire verticale"
```

---

### 3. **PoseDetectionService** (`lib/services/pose_detection_service.dart`)

**Responsabilité**: Interface Flutter ↔ Python MediaPipe (TODO)

```dart
class PoseDetectionService {
  static const MethodChannel _channel = 
      MethodChannel('com.smartsquat/pose_detection');
  
  // Analyser une frame
  Future<Map<String, dynamic>?> analyzeFrame(Uint8List imageBytes);
  
  // Calculer score de positionnement
  Future<double> calculatePositionScore(Uint8List imageBytes);
  
  // Détecter erreurs de squat
  Future<List<String>> detectSquatErrors(Uint8List imageBytes);
}
```

**Communication**:
```
Flutter (Dart) ←→ MethodChannel ←→ Python (MediaPipe)
```

---

### 4. **LearningService** (`lib/services/learning_service.dart`)

**Responsabilité**: Gestion du programme d'apprentissage (Supabase)

```dart
class LearningService {
  // Récupérer programme de la semaine
  Future<WeekProgram?> getWeekProgram(int weekNumber);
  
  // Sauvegarder session
  Future<void> saveSession(LearningSession session);
  
  // Récupérer historique
  Future<List<LearningSession>> getSessionHistory(String userId);
}
```

**Base de données** (Supabase):
```sql
-- Table: learning_sessions
CREATE TABLE learning_sessions (
  id UUID PRIMARY KEY,
  user_id UUID REFERENCES auth.users,
  week_number INT,
  session_date TIMESTAMP,
  repetitions INT,
  errors_detected JSONB,
  metrics JSONB,
  created_at TIMESTAMP
);
```

---

## 🐍 Modules Python

### 1. **squat_analyzer_github.py** (PRINCIPAL)

**Source**: Basé sur le code du repo GitHub cloné

**Classe**: `SquatAnalyzerGitHub`

**Fonctionnalités**:
```python
class SquatAnalyzerGitHub:
    def __init__(self):
        # Initialiser MediaPipe Pose
        self.mp_pose = mp.solutions.pose
        self.pose = self.mp_pose.Pose(
            min_detection_confidence=0.5,
            min_tracking_confidence=0.5
        )
        
        # Variables de comptage
        self.counter = 0
        self.stage = None  # 'up' ou 'down'
    
    def calculate_angle(self, a, b, c):
        """Calcul angle entre 3 points"""
        # Logique exacte du repo GitHub
    
    def check_hip_landmark(self, landmarks):
        """Vérifie si hip landmark détecté"""
        hip = landmarks[self.mp_pose.PoseLandmark.RIGHT_HIP.value]
        return hip.visibility > 0.7
    
    def calculate_position_score(self, landmarks):
        """Score de positionnement (0-100%)"""
        # Retourne 0 si hip non détecté
        # Sinon calcule score basé sur:
        # - Visibilité landmarks (40 pts)
        # - Position centrée (30 pts)
        # - Taille dans cadre (30 pts)
    
    def analyze_frame(self, frame):
        """Analyse complète d'une frame"""
        # Détecte pose
        # Calcule angles (genou, hanche)
        # Compte répétitions
        # Retourne métriques
```

**Logique de comptage** (du repo GitHub):
```python
# Détection répétition
if angle_knee > 169:
    stage = "up"
if angle_knee <= 90 and stage == "up":
    stage = "down"
    counter += 1  # Répétition complète
```

**Utilisation**:
```python
analyzer = SquatAnalyzerGitHub()
cap = cv2.VideoCapture(0)

while cap.isOpened():
    ret, frame = cap.read()
    result = analyzer.analyze_frame(frame)
    
    if result:
        print(f"Reps: {result['repetitions']}")
        print(f"Knee angle: {result['knee_angle']}°")
        print(f"Hip angle: {result['hip_angle']}°")
```

---

### 2. **squat_detector.py** (Avancé)

**Classe**: `SquatDetector`

**Fonctionnalités avancées**:
```python
class SquatDetector:
    def detect_errors(self, landmarks):
        """Détecte les 6 erreurs sagittales"""
        errors = []
        
        # E1: Butt wink (flexion lombaire)
        if self._check_butt_wink(landmarks):
            errors.append('E1')
        
        # E2: Talons décollés
        if self._check_heel_lift(landmarks):
            errors.append('E2')
        
        # E3: Forward lean (tronc > 45°)
        if self._check_forward_lean(landmarks):
            errors.append('E3')
        
        # E4: Profondeur insuffisante
        if self._check_depth(landmarks):
            errors.append('E4')
        
        # E5: Genou dépasse orteil
        if self._check_knee_over_toe(landmarks):
            errors.append('E5')
        
        # E6: Trajectoire non verticale
        if self._check_trajectory(landmarks):
            errors.append('E6')
        
        return errors
    
    def calculate_metrics(self, landmarks):
        """Calcule métriques détaillées"""
        return {
            'valgus_angle': self._calculate_valgus(landmarks),
            'depth': self._calculate_depth(landmarks),
            'symmetry': self._calculate_symmetry(landmarks),
            'trunk_angle': self._calculate_trunk_angle(landmarks)
        }
```

---

### 3. **pose_analyzer.py** (Base)

**Classe**: `PoseAnalyzer`

**Fonctionnalités de base**:
```python
class PoseAnalyzer:
    def analyze_pose(self, image_path):
        """Analyse basique d'une image"""
        # Charge image
        # Détecte pose
        # Retourne landmarks
    
    def draw_landmarks(self, image, landmarks):
        """Dessine landmarks sur image"""
        # Utilise mp_drawing
```

---

## 🔄 Flux utilisateur

### Flux complet du Mode Apprentissage

```
┌─────────────────────────────────────────────────────────────┐
│ 1. LEARNING MODE SCREEN                                     │
│    - Affiche semaine actuelle (ex: Semaine 1)               │
│    - Objectifs: "Apprendre position de base"                │
│    - Paramètres: 3 séries × 8 reps × 4-2-4 × 2min          │
│    - Focus: "Talons au sol + Pas de butt wink"             │
│    - Seuil: 80%                                             │
└─────────────────────────────────────────────────────────────┘
                            │
                            ▼ [Démarrer la session]
┌─────────────────────────────────────────────────────────────┐
│ 2. CALIBRATION SCREEN                                       │
│    - Demande accès caméra arrière                           │
│    - Affiche vidéo en temps réel                            │
│    - Détecte hip landmark                                   │
│    - Si hip détecté:                                        │
│      → Affiche score de positionnement (0-100%)             │
│      → Feedback audio toutes les 5-7 sec                    │
│      → Auto-transition à 80%                                │
│    - Bouton Skip disponible                                 │
└─────────────────────────────────────────────────────────────┘
                            │
                            ▼ [Score >= 80% OU Skip]
┌─────────────────────────────────────────────────────────────┐
│ 3. LIVE ANALYSIS SCREEN                                     │
│    - Caméra en temps réel                                   │
│    - Landmarks MediaPipe overlay                            │
│    - Comptage automatique répétitions                       │
│    - Détection erreurs E1-E6                                │
│    - Feedback audio immédiat                                │
│    - Métriques: Valgus, Profondeur, Symétrie               │
│    - Inclinaison tronc en haut à droite                     │
│    - Bannière erreur en rouge si détectée                   │
└─────────────────────────────────────────────────────────────┘
                            │
                            ▼ [Arrêter la session]
┌─────────────────────────────────────────────────────────────┐
│ 4. DIALOG RÉSUMÉ                                            │
│    - Répétitions effectuées: X                              │
│    - Erreurs détectées: Y                                   │
│    - Sauvegarde dans Supabase                               │
│    - Retour Learning Mode Screen                            │
└─────────────────────────────────────────────────────────────┘
```

---

## 🔗 Intégration MediaPipe

### Architecture de communication

```
┌──────────────────────────────────────────────────────────┐
│                    FLUTTER APP                           │
│                                                          │
│  ┌────────────────────────────────────────────┐         │
│  │  CalibrationScreen / LiveAnalysisScreen    │         │
│  └────────────────────────────────────────────┘         │
│                      │                                   │
│                      ▼                                   │
│  ┌────────────────────────────────────────────┐         │
│  │       PoseDetectionService                 │         │
│  │  (MethodChannel: pose_detection)           │         │
│  └────────────────────────────────────────────┘         │
│                      │                                   │
└──────────────────────┼───────────────────────────────────┘
                       │
                       ▼ MethodChannel
┌──────────────────────────────────────────────────────────┐
│              PLATFORM CHANNEL (Android)                  │
│                                                          │
│  ┌────────────────────────────────────────────┐         │
│  │  PoseDetectionPlugin.java                  │         │
│  │  - handleMethodCall()                      │         │
│  │  - analyzeFrame()                          │         │
│  │  - calculatePositionScore()                │         │
│  └────────────────────────────────────────────┘         │
│                      │                                   │
└──────────────────────┼───────────────────────────────────┘
                       │
                       ▼ Chaquopy / Python Bridge
┌──────────────────────────────────────────────────────────┐
│                  PYTHON LAYER                            │
│                                                          │
│  ┌────────────────────────────────────────────┐         │
│  │  squat_analyzer_github.py                  │         │
│  │  - SquatAnalyzerGitHub                     │         │
│  │  - analyze_frame()                         │         │
│  │  - calculate_position_score()              │         │
│  │  - check_hip_landmark()                    │         │
│  │  - detect_errors()                         │         │
│  └────────────────────────────────────────────┘         │
│                      │                                   │
│                      ▼                                   │
│  ┌────────────────────────────────────────────┐         │
│  │         MediaPipe Pose                     │         │
│  │  - Détection 33 landmarks                  │         │
│  │  - Tracking en temps réel                  │         │
│  └────────────────────────────────────────────┘         │
│                                                          │
└──────────────────────────────────────────────────────────┘
```

### Exemple d'appel

**Flutter → Python**:
```dart
// Dans CalibrationScreen
final score = await PoseDetectionService.calculatePositionScore(imageBytes);

// Dans LiveAnalysisScreen
final result = await PoseDetectionService.analyzeFrame(imageBytes);
// result = {
//   'repetitions': 5,
//   'knee_angle': 87.5,
//   'hip_angle': 92.3,
//   'errors': ['E2', 'E3'],
//   'metrics': {
//     'valgus': 0.0,
//     'depth': 'OK',
//     'symmetry': 98
//   }
// }
```

**Python → Flutter**:
```python
# Dans squat_analyzer_github.py
def analyze_frame(self, frame):
    # ... analyse MediaPipe ...
    
    return {
        'repetitions': self.counter,
        'knee_angle': round(angle_knee, 2),
        'hip_angle': round(angle_hip, 2),
        'errors': detected_errors,
        'metrics': {
            'valgus': valgus_angle,
            'depth': depth_status,
            'symmetry': symmetry_percent
        }
    }
```

---

## 🚀 Prochaines étapes

### Phase 1: Intégration MediaPipe (PRIORITAIRE)

- [ ] **1.1** Créer `PoseDetectionPlugin.java` (Android)
  - Implémenter MethodChannel
  - Intégrer Chaquopy pour Python
  - Gérer conversion image Flutter → Python

- [ ] **1.2** Connecter `squat_analyzer_github.py`
  - Tester détection hip landmark
  - Tester calcul score de positionnement
  - Tester comptage répétitions

- [ ] **1.3** Implémenter `PoseDetectionService.dart`
  - `calculatePositionScore()` pour Calibration
  - `analyzeFrame()` pour Live Analysis
  - Gestion erreurs et timeouts

- [ ] **1.4** Intégrer dans les écrans
  - CalibrationScreen: score réel au lieu de simulé
  - LiveAnalysisScreen: métriques réelles au lieu de simulées

### Phase 2: Détection d'erreurs avancée

- [ ] **2.1** Implémenter les 6 erreurs sagittales
  - E1: Butt wink (flexion lombaire)
  - E2: Talons décollés
  - E3: Forward lean (> 45°)
  - E4: Profondeur insuffisante
  - E5: Genou dépasse orteil
  - E6: Trajectoire non verticale

- [ ] **2.2** Feedback audio en temps réel
  - Déclencher TTS lors de détection erreur
  - Éviter spam (max 1 feedback / 3 secondes)

- [ ] **2.3** Affichage visuel des erreurs
  - Bannière rouge avec message
  - Highlight du landmark concerné

### Phase 3: Sauvegarde et historique

- [ ] **3.1** Sauvegarder sessions dans Supabase
  - Table `learning_sessions`
  - Métriques complètes (JSON)
  - Erreurs détectées

- [ ] **3.2** Écran historique
  - Liste des sessions passées
  - Graphiques de progression
  - Comparaison semaine par semaine

### Phase 4: Programme de 28 semaines

- [ ] **4.1** Implémenter logique de progression
  - Critères de passage Semaine N → N+1
  - Déblocage automatique
  - Notifications de progression

- [ ] **4.2** Variantes de squat
  - Squat pause (S11)
  - Squat tempo lent (S12)
  - Squat montée explosive (S14)

### Phase 5: Optimisations

- [ ] **5.1** Performance
  - Réduire latence caméra → analyse
  - Optimiser détection MediaPipe (30 FPS)
  - Cache des résultats

- [ ] **5.2** UX
  - Animations de transition
  - Haptic feedback
  - Mode sombre/clair

---

## 📊 Métriques de succès

### Calibration
- ✅ Détection hip landmark: > 95% de réussite
- ✅ Score de positionnement: précision ± 5%
- ✅ Temps moyen de calibration: < 10 secondes

### Live Analysis
- ✅ Détection répétitions: précision > 90%
- ✅ Détection erreurs: sensibilité > 85%
- ✅ Latence feedback: < 500ms
- ✅ FPS caméra: ≥ 24 FPS

### Engagement
- ✅ Taux de complétion session: > 80%
- ✅ Progression semaine: > 70% des utilisateurs
- ✅ Satisfaction utilisateur: > 4/5

---

## 🔧 Dépendances

### Flutter (pubspec.yaml)
```yaml
dependencies:
  camera: ^0.10.5
  flutter_tts: ^3.8.3
  supabase_flutter: ^2.0.0
  
dev_dependencies:
  flutter_test:
    sdk: flutter
```

### Python (requirements.txt)
```txt
mediapipe==0.10.9
opencv-python==4.8.1.78
numpy==1.24.3
```

### Android (build.gradle)
```gradle
// Chaquopy pour Python
plugins {
    id 'com.chaquo.python' version '15.0.1'
}

chaquopy {
    defaultConfig {
        version "3.8"
        pip {
            install "mediapipe==0.10.9"
            install "opencv-python==4.8.1.78"
            install "numpy==1.24.3"
        }
    }
}
```

---

## 📝 Notes importantes

### Limitations actuelles
1. **Vue sagittale uniquement**: Le valgus du genou n'est PAS détectable (nécessite vue frontale)
2. **Asymétries non détectées**: Nécessite vue frontale complémentaire
3. **Simulation active**: Les écrans fonctionnent en mode simulé en attendant l'intégration MediaPipe

### Protocole scientifique
- Basé sur `Squat_VueSagittale_16_40.md`
- Population cible: 16-40 ans
- Poids de corps uniquement
- 3 stades d'apprentissage (Fitts & Posner, 1967)
- Durée totale: 20-28 semaines

### Sécurité
- Permissions caméra demandées explicitement
- Données stockées de manière sécurisée (Supabase RLS)
- Pas de partage de vidéo (analyse locale uniquement)

---

## 📚 Références

1. **Protocole scientifique**: `instructions/Squat_VueSagittale_16_40.md`
2. **Design UI**: `instructions/8_si_aprestisage/code.html` et `instructions/9_si_training/code.html`
3. **Repo GitHub**: Code source du squat analyzer cloné
4. **MediaPipe**: https://google.github.io/mediapipe/solutions/pose.html

---

## ✅ Checklist de déploiement

Avant de déployer en production:

- [ ] Tester sur Samsung S22 (résolution 1080 x 2340)
- [ ] Tester sur iPhone (résolution différente)
- [ ] Vérifier permissions caméra (Android + iOS)
- [ ] Tester feedback audio (volume, clarté)
- [ ] Vérifier sauvegarde Supabase
- [ ] Tester mode hors ligne (cache local)
- [ ] Optimiser taille APK (< 50 MB)
- [ ] Documenter API pour équipe backend

---

**Dernière mise à jour**: 16 mai 2026, 00:00 UTC+1
**Version**: 1.0.0
**Auteur**: Smart Squat Team
