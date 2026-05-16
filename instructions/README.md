# 🏋️ SquatCoach AI — Analyse Biomécanique du Squat en Temps Réel

> **PFE 2025/2026** · BOUZOUF Nored-dine · Université Hassan 1er – Settat
> Encadrant : EL BAKKOUCH Redouane · L3 Technologies du Sport

---

## 📋 Table des Matières

1. [Vue d'ensemble](#vue-densemble)
2. [Architecture](#architecture)
3. [Stack technologique](#stack-technologique)
4. [Structure du projet](#structure-du-projet)
5. [Mode Apprentissage — 3 semaines](#mode-apprentissage)
6. [Mode Entraînement — Autorégulation](#mode-entraînement)
7. [Indicateurs clés](#indicateurs-clés)
8. [Formules scientifiques](#formules-scientifiques)
9. [Landmarks MediaPipe BlazePose](#landmarks-mediapipe-blazepose)
10. [Base de données SQLite](#base-de-données-sqlite)
11. [Roadmap de développement](#roadmap-de-développement)
12. [Installation](#installation)
13. [Références scientifiques](#références-scientifiques)

---

## Vue d'ensemble

**SquatCoach AI** est une application mobile Flutter qui analyse en temps réel la technique du squat via la caméra du smartphone — **sans capteur externe, entièrement hors-ligne, coût nul**.

### Ce que fait l'application :
```
Filmer l'utilisateur
      ↓
MediaPipe BlazePose détecte 33 landmarks
      ↓
Calcul des angles articulaires (genou, hanche, tronc)
      ↓
Détection des erreurs techniques → TET%
      ↓
Feedback immédiat (visuel + sonore + haptique)
      ↓
Stockage de la progression (SQLite + pandas)
```

### Deux modes :

| Mode | Public | Ce qui est actif |
|------|--------|-----------------|
| **Mode Apprentissage** (3 semaines) | Débutants | Posture uniquement → TET% → SMM |
| **Mode Entraînement** | Confirmés | Posture + MCV + VL% + Autorégulation 1RM |

---

## Architecture

```
┌────────────────────────────────────────────────────────┐
│                   APPLICATION FLUTTER                   │
│                                                        │
│   ┌─────────────┐  ┌──────────────┐  ┌─────────────┐  │
│   │  UI Flutter │  │ Logique Sci. │  │   SQLite +  │  │
│   │  (Dart)     │◄►│  (Python /   │◄►│   pandas    │  │
│   │  Overlays   │  │   NumPy)     │  │   Données   │  │
│   └─────────────┘  └──────────────┘  └─────────────┘  │
│          │                │                            │
│          ▼                ▼                            │
│   ┌─────────────┐  ┌──────────────┐                   │
│   │   OpenCV    │→ │  MediaPipe   │                   │
│   │  (>= 4.8)  │  │  BlazePose   │                   │
│   │ Flux vidéo  │  │ 33 landmarks │                   │
│   └─────────────┘  └──────┬───────┘                   │
│                            │                           │
│                   ┌────────▼───────┐                   │
│                   │ Filtre Kalman  │                   │
│                   │ (NumPy) lissage│                   │
│                   └────────────────┘                   │
└────────────────────────────────────────────────────────┘
     100% LOCAL — Aucun serveur — Aucun réseau requis
```

---

## Stack Technologique

| Composant | Technologie | Rôle |
|-----------|-------------|------|
| Interface | Flutter / Dart >= 3.x | UI temps réel, navigation, overlays, 60-120 FPS |
| Vision | MediaPipe BlazePose | 33 landmarks, angles, MCV — moteur UNIQUE |
| Vidéo | OpenCV >= 4.8 | Capture frames, rendu squelette coloré |
| Calcul | NumPy | Kalman, angles, TET%, 1RM, MCV, VL% |
| Données | pandas | DataFrames sessions, courbes progression, export CSV |
| Stockage | SQLite | Historique séances, SMM, 1RM — ~500 KB/série |
| Audio | Flutter TTS | Feedback vocal synthétisé en temps réel |

---

## Structure du Projet

```
squat_coach_ai/
│
├── lib/                              # Code Flutter / Dart
│   ├── main.dart
│   ├── screens/
│   │   ├── home_screen.dart          # Accueil — choix du mode
│   │   ├── learning_mode/
│   │   │   ├── learning_screen.dart
│   │   │   ├── week1_screen.dart     # Phase cognitive
│   │   │   ├── week2_screen.dart     # Phase associative
│   │   │   └── week3_screen.dart     # Phase pré-autonome
│   │   └── training_mode/
│   │       ├── goal_selection.dart   # Choix objectif
│   │       ├── warmup_screen.dart    # Échauffement NSCA
│   │       ├── oneRM_test_screen.dart# Test 1RM (1 seule fois)
│   │       └── session_screen.dart   # Séance + autorégulation
│   ├── widgets/
│   │   ├── skeleton_overlay.dart     # Squelette OpenCV coloré
│   │   ├── tet_display.dart          # TET% temps réel
│   │   ├── mcv_gauge.dart            # Jauge MCV m/s
│   │   ├── vl_indicator.dart         # VL% + signal arrêt
│   │   └── smm_progress.dart         # Pastilles 0/3 → 3/3
│   └── models/
│       ├── session.dart
│       └── user_profile.dart
│
├── python/                           # Calculs scientifiques
│   ├── pose_analyzer.py              # Interface MediaPipe
│   ├── angle_calculator.py           # Angles articulaires
│   ├── kalman_filter.py              # Filtre de Kalman NumPy
│   ├── tet_calculator.py             # TET% par répétition
│   ├── mcv_estimator.py              # MCV landmarks 23-24
│   ├── vl_monitor.py                 # VL% + signal arrêt
│   ├── oneRM_calculator.py           # Brzycki + Mayhew
│   ├── autoregulation.py             # STAR Autorégulation séance
│   └── score_q.py                    # Score Q séance
│
├── data/
│   ├── squat_coach.db                # Base SQLite
│   └── exports/                      # CSV pandas
│
├── assets/
│   └── sounds/
│
├── test/
│   ├── angle_tests.dart
│   └── formula_tests.dart
│
├── pubspec.yaml
├── requirements.txt
└── README.md
```

---

## Mode Apprentissage

> **Objectif** : Apprendre le schéma moteur du squat AVANT d'ajouter des charges.
> Fondé sur Schmidt (1975), Fitts & Posner (1967), Sweller (1988), Wulf & Lewthwaite (2016).

### Pourquoi poids de corps uniquement ?
Sweller (1988) : en phase cognitive, ajouter une charge externe crée une **double contrainte attentionnelle** qui ralentit l'apprentissage. Sans charge = 100% de l'attention sur le patron moteur.

---

### Semaine 1 — Phase Cognitive (TET% cible < 50%)

```
Objectif : Repérer et ancrer les positions articulaires clés
Tempo    : 3-1-3 (lent, contrôlé)
Fréquence: 3 séances / semaine
VBT      : Non actif

Série 1 :  6 reps | 90 sec | Repérage genou / hanche
Série 2 :  6 reps | 90 sec | Correction valgus
Série 3 :  8 reps | 90 sec | Profondeur 90° proprioception
Série 4 :  8 reps | 90 sec | Consolidation schéma
```

### Semaine 2 — Phase Associative (TET% cible < 35%)

```
Objectif : Fluidifier, corriger par volume
Tempo    : 2-1-2
VBT      : Affiché informatif uniquement (pas d'arrêt auto)

Série 1 :  8 reps | 75 sec | Fluidification descente
Série 2 :  8 reps | 75 sec | Symétrie hanches / valgus
Série 3 : 10 reps | 75 sec | Régularisation sur volume
Série 4 : 10 reps | 75 sec | Endurance technique
```

### Semaine 3 — Phase Pré-Autonome (TET% cible < 20%)

```
Objectif : Automatiser sous fatigue légère
Tempo    : 2-1-1 (proche du rythme naturel)
VBT      : Informatif + feedback tri-modal actif

Série 1 : 10 reps | 60 sec | Automatisation schéma complet
Série 2 : 10 reps | 60 sec | Endurance technique
Série 3 : 12 reps | 60 sec | Volume maximal poids de corps
Série 4 : 12 reps | 60 sec | Consolidation finale
```

---

### SMM — Score de Maîtrise du Mouvement

Critère de passage automatique. **Logique ET : les 3 conditions simultanément.**

| Condition | S1 → S2 | S2 → S3 | S3 → Mode Entraînement |
|-----------|---------|---------|----------------------|
| TET% moyen | < 50% (2 séances) | < 35% (2 séances) | < 20% (2 séances) |
| Valgus absent | >= 70% reps | >= 80% reps | >= 85% reps |
| Séances complétées | 2 sur 3 | 2 sur 3 | 3 sur 3 |

Affichage UI : pastilles **0/3 → 1/3 → 2/3 → 3/3** (vert/rouge) en fin de séance.

---

## Mode Entraînement

### CONCEPT CENTRAL : Test 1RM une seule fois + Autorégulation à chaque séance

```
╔══════════════════════════════════════════════════════════╗
║  ETAPE 1 — TEST 1RM (une seule fois, 1ère utilisation)  ║
║                                                          ║
║  Échauffement NSCA (5 séries progressives) :            ║
║  30% → 50% → 65% → 75% → 85% 1RM estimé               ║
║         ↓                                               ║
║  Charge 70-85% · Reps jusqu'à VL% >= 40%               ║
║         ↓                                               ║
║  Brzycki (<=10 reps) ou Mayhew (>10 reps)              ║
║         ↓                                               ║
║  1RM stocké en SQLite                                   ║
╚══════════════════════════════════════════════════════════╝

         ↓  A PARTIR DE LA, CHAQUE SÉANCE :

╔══════════════════════════════════════════════════════════╗
║  ETAPE 2 — AUTORÉGULATION (début de chaque séance)     ║
║                                                          ║
║  1ère série → 1ère répétition                          ║
║         ↓                                               ║
║  MediaPipe mesure MCV_rep1                             ║
║         ↓                                               ║
║  MCV_rep1 → recalcule le %1RM REEL du jour             ║
║  (González-Badillo R²>0.95 : MCV ↔ %1RM)              ║
║         ↓                                               ║
║  App ajuste AUTOMATIQUEMENT :                          ║
║    • Charge de travail (kg)                            ║
║    • Nombre de séries                                  ║
║    • Nombre de répétitions                             ║
║    • Seuil VL% d'arrêt                                ║
║         ↓                                               ║
║  VL% surveille chaque rep suivante                     ║
║  → Signal arrêt quand seuil atteint                    ║
╚══════════════════════════════════════════════════════════╝
```

### Pourquoi autoréguluer via MCV_rep1 ?

Le 1RM **change chaque jour** selon la fatigue, le sommeil, le stress. La MCV de la 1ère répétition reflète la **capacité réelle du jour**. Cela évite de prescrire trop lourd un jour de fatigue ou trop léger un bon jour.

---

### Prescription par objectif (après autorégulation) :

| Objectif | %1RM | Séries x Reps | MCV cible | Seuil VL% arrêt | Repos |
|----------|------|--------------|-----------|-----------------|-------|
| Force maximale | 85-100% | 3-5 x 1-5 | 0.35-0.50 m/s | 15-20% | 3-5 min |
| Hypertrophie | 67-85% | 3-4 x 6-12 | 0.50-0.85 m/s | 25-30% | 1-2 min |
| Puissance | 75-90% | 3-5 x 3-6 | 0.75-1.00 m/s | 10-15% | 2-5 min |
| Endurance-force | 50-67% | 2-3 x 15-20 | > 1.00 m/s | 35-45% | 30-60 sec |

### Signal d'arrêt de série :
```
VL% >= seuil  →  Overlay rouge  +  Son  +  Vibration
```

---

## Indicateurs Clés

### TET% — Taux d'Erreur Technique

```python
TET% = (repetitions_avec_erreur / total_repetitions) * 100
```

**3 critères binaires évalués par MediaPipe à chaque répétition :**

| Critère | Landmarks | Condition erreur | Overlay |
|---------|-----------|-----------------|---------|
| Valgus genou | 25, 26, 27, 28 | Déviation > 10° | Rouge |
| Inclinaison tronc | 11, 23 | Angle > 45° vs verticale | Orange |
| Profondeur insuffisante | 23, 25, 27 | Flexion genou < 90° | Orange |

---

### Score Q — Indicateur de séance (Mode Apprentissage)

```python
Score_Q = 0.34 * score_genou + 0.33 * score_tronc + 0.33 * score_symetrie
# Score de 0 à 100 — affiché en fin de séance
```

| Composante | Poids | Calcul |
|------------|-------|--------|
| Flexion genou | 34% | 100 - pénalité si < 90° ou valgus > 10° |
| Inclinaison tronc | 33% | 100 - pénalité si > 45° |
| Symétrie hanches | 33% | 100 - déviation latérale normalisée |

---

### MCV — Vitesse Concentrique Moyenne

```python
MCV = deplacement_vertical(landmarks_23_24) / temps  # en m/s
```
- Calculée frame par frame via MediaPipe
- Précision optimale pour MCV > 0.50 m/s
- En Mode Apprentissage S1 : non calculée (tempo 3-1-3 trop lent)

---

### VL% — Velocity Loss

```python
VL% = ((MCV_rep1 - MCV_repN) / MCV_rep1) * 100
```
- `MCV_rep1` = vitesse 1ère rep de la série = référence du jour
- Recalculé à chaque répétition suivante
- Signal d'arrêt automatique quand `VL% >= seuil_objectif`

---

## Formules Scientifiques

### 1RM Brzycki (1 à 10 répétitions)
```python
def brzycki(charge_kg: float, reps: int) -> float:
    """NSCA recommandé. Précision ±3.4% sur 246 sujets."""
    return charge_kg / (1.0278 - 0.0278 * reps)
```

### 1RM Mayhew (plus de 10 répétitions)
```python
import math
def mayhew(charge_kg: float, reps: int) -> float:
    """Utilisé automatiquement au-delà de 10 reps."""
    return charge_kg / (0.522 + 0.419 * math.exp(-0.055 * reps))
```

### Sélection automatique
```python
def estimate_1RM(charge_kg: float, reps: int) -> float:
    if reps <= 10:
        return brzycki(charge_kg, reps)
    else:
        return mayhew(charge_kg, reps)
```

### Calcul d'angle articulaire (3 points)
```python
import numpy as np

def calculate_angle(point_a, point_b, point_c) -> float:
    """
    point_b = sommet de l'angle
    Exemple genou : point_a = hanche (23), point_b = genou (25), point_c = cheville (27)
    """
    ba = np.array(point_a) - np.array(point_b)
    bc = np.array(point_c) - np.array(point_b)
    cosine = np.dot(ba, bc) / (np.linalg.norm(ba) * np.linalg.norm(bc))
    return np.degrees(np.arccos(np.clip(cosine, -1.0, 1.0)))
```

### Autorégulation par MCV_rep1
```python
def autoregulate_session(mcv_rep1: float, one_rm_stored: float, goal: str) -> dict:
    """
    Recalcule la prescription du jour à partir de la MCV de la 1ère répétition.
    Basé sur González-Badillo & Sánchez-Medina (2010) R²>0.95

    Table MCV → %1RM :
    MCV < 0.35        → ~90-100% 1RM  (force maximale absolue)
    MCV 0.35-0.50     → ~80-90%  1RM  (force maximale)
    MCV 0.50-0.75     → ~70-80%  1RM  (force-vitesse lourd)
    MCV 0.75-1.00     → ~60-70%  1RM  (hypertrophie)
    MCV 1.00-1.30     → ~45-60%  1RM  (force-vitesse léger)
    MCV > 1.30        → <45%     1RM  (endurance-force)
    """
    pct_1rm_today = mcv_to_percent_1rm(mcv_rep1)
    charge_today_kg = one_rm_stored * (pct_1rm_today / 100)

    return {
        "charge_kg"        : round(charge_today_kg, 1),
        "pct_1rm_today"    : pct_1rm_today,
        "sets_reps"        : prescribe_sets_reps(goal, pct_1rm_today),
        "vl_threshold_pct" : get_vl_threshold(goal),
        "rest_seconds"     : get_rest_time(goal)
    }
```

### Filtre de Kalman (lissage trajectoires landmarks)
```python
# Réduit le bruit de 60-80% sans délai perceptible (<15 ms)
# Appliqué à TOUTES les trajectoires avant calcul des angles
# Voir python/kalman_filter.py pour l'implémentation complète NumPy
```

---

## Landmarks MediaPipe BlazePose

```
Landmark 11  : Epaule gauche
Landmark 23  : Hanche gauche  ──> Angle TRONC + déplacement vertical (MCV)
Landmark 24  : Hanche droite  ──> Symétrie hanches + déplacement vertical (MCV)

Landmark 23  : Hanche gauche  ──┐
Landmark 25  : Genou gauche   ──┤ Angle FLEXION GENOU et HANCHE
Landmark 27  : Cheville gauche──┘

Landmark 25  : Genou gauche   ──┐
Landmark 26  : Genou droit    ──┤ VALGUS (déviation axiale)
Landmark 27  : Cheville gauche──┤
Landmark 28  : Cheville droite──┘
```

### Seuils d'alerte à coder :

| Articulation | Plage correcte | Seuil erreur |
|-------------|---------------|--------------|
| Genou (flexion) | 90°-140° | < 90° : profondeur insuffisante |
| Hanche (flexion) | > 80° | < 80° : squat partiel |
| Tronc (inclinaison) | <= 45° | >= 45° : risque L4-L5 |
| Axe genou | aligné 2e orteil | déviation > 10° : valgus |

---

## Base de Données SQLite

```sql
-- Profil + 1RM (calculé une seule fois)
CREATE TABLE user_profile (
    id           INTEGER PRIMARY KEY,
    name         TEXT,
    one_rm_kg    REAL,    -- Stocké après le test unique
    one_rm_date  TEXT,    -- Date du test
    smm_week     INTEGER DEFAULT 1
);

-- Séances
CREATE TABLE sessions (
    id            INTEGER PRIMARY KEY AUTOINCREMENT,
    date          TEXT NOT NULL,
    mode          TEXT NOT NULL,   -- 'learning' ou 'training'
    week          INTEGER,         -- 1, 2 ou 3 (apprentissage)
    goal          TEXT,            -- 'force'/'hypertrophie'/'puissance'/'endurance'
    total_reps    INTEGER,
    error_reps    INTEGER,
    tet_percent   REAL,
    score_q       REAL,
    mcv_rep1      REAL,            -- MCV 1ère rep = référence autorégulation
    auto_pct_1rm  REAL,            -- %1RM calculé par autorégulation du jour
    avg_mcv       REAL,
    max_vl        REAL
);

-- Répétitions individuelles
CREATE TABLE repetitions (
    id           INTEGER PRIMARY KEY AUTOINCREMENT,
    session_id   INTEGER,
    serie_number INTEGER,
    rep_number   INTEGER,
    knee_angle   REAL,
    hip_angle    REAL,
    trunk_angle  REAL,
    valgus       INTEGER,  -- 0 ou 1
    depth_ok     INTEGER,  -- 0 ou 1
    trunk_ok     INTEGER,  -- 0 ou 1
    mcv          REAL,
    vl_percent   REAL,
    FOREIGN KEY (session_id) REFERENCES sessions(id)
);
```

---

## Feedback Multimodal

| Canal | Déclencheur | Implémentation |
|-------|------------|----------------|
| Visuel | Continu | Overlay squelette OpenCV — vert / orange / rouge |
| Auditif | Erreur détectée | FlutterTts.speak() — focus externe |
| Haptique | Arrêt de série VL% | HapticFeedback.vibrate() |

**Règle feedback auditif** (Wulf & Lewthwaite, 2016) — formuler sur l'EFFET, pas sur le segment :
- OK : "Pousse le sol vers le bas"
- PAS OK : "Fléchis le genou à 90°"

---

## Roadmap de Développement

### Phase 1 — Setup et flux caméra
- [ ] Créer projet Flutter
- [ ] Intégrer OpenCV — afficher flux caméra
- [ ] Intégrer MediaPipe BlazePose
- [ ] Afficher les 33 landmarks en overlay temps réel

### Phase 2 — Calcul des angles
- [ ] calculate_angle() pour genou, hanche, tronc
- [ ] Filtre de Kalman sur les trajectoires landmarks
- [ ] Seuils d'alerte (valgus, inclinaison, profondeur)
- [ ] Overlay couleur vert / orange / rouge

### Phase 3 — Détection répétitions + TET%
- [ ] Détecter début/fin de chaque répétition
- [ ] Calculer TET% par répétition et par séance
- [ ] Calculer Score Q en fin de séance
- [ ] Stocker en SQLite

### Phase 4 — Mode Apprentissage complet
- [ ] Protocole S1 / S2 / S3
- [ ] Logique SMM (3 conditions ET)
- [ ] Pastilles 0/3 → 3/3
- [ ] Feedback audio TTS
- [ ] Courbe TET% sur 9 séances

### Phase 5 — MCV + VL%
- [ ] Calcul MCV depuis landmarks 23-24 frame par frame
- [ ] Calcul VL% en temps réel
- [ ] Signal arrêt automatique (son + vibration + rouge)

### Phase 6 — Test 1RM + Autorégulation
- [ ] Protocole échauffement NSCA (5 séries)
- [ ] Test 1RM avec arrêt VL% >= 40%
- [ ] Formules Brzycki / Mayhew (sélection auto)
- [ ] autoregulate_session() via MCV_rep1 chaque séance
- [ ] Prescription automatique (charge, séries, reps, seuil VL%)

### Phase 7 — Mode Entraînement complet
- [ ] Flux complet (objectif → échauffement → séance → rapport)
- [ ] Courbes progression 1RM + MCV (graphiques Flutter)
- [ ] Export CSV pandas

### Phase 8 — Tests et finalisation
- [ ] Tests unitaires formules
- [ ] Tests intégration vidéo → angles → TET%
- [ ] Tests sur appareil réel
- [ ] Rapport PFE

---

## Installation

```bash
git clone https://github.com/[username]/squat-coach-ai.git
cd squat-coach-ai

# Python
pip install mediapipe opencv-python numpy pandas

# Flutter
flutter pub get
flutter run
```

### requirements.txt
```
mediapipe>=0.10
opencv-python>=4.8
numpy>=1.24
pandas>=2.0
```

### pubspec.yaml — dépendances clés
```yaml
dependencies:
  flutter:
    sdk: flutter
  camera: ^0.10.0
  flutter_tts: ^3.8.0
  sqflite: ^2.3.0
  path_provider: ^2.1.0
  fl_chart: ^0.65.0
```

---

## Références Scientifiques

| Concept | Auteur(s) | Valeur clé |
|---------|-----------|-----------|
| Validité BlazePose genou | Kwon et al. (2022) | r = 0.91 vs Vicon 3D |
| Précision 2D sagittale | Wretenberg et al. (1996) | Erreur < 5% vs 3D |
| Valgus → risque LCA | Hewett et al. (2005) | +40-70% contrainte LCA |
| Tronc → compression L4-L5 | Cholewicki et al. (1991) | > 3000 N |
| Profondeur → recrutement fessier | Caterisano et al. (2002) | +16% entre 45° et 90° |
| MCV ↔ %1RM — BASE AUTOREGULATION | González-Badillo & Sánchez-Medina (2010) | R² > 0.95 |
| VL% et fatigue neuromusculaire | Sánchez-Medina & González-Badillo (2011) | VL% supérieur au RPE |
| VL% 20% vs 40% | Pareja-Blanco et al. (2017) | -32% fatigue, mêmes gains |
| Formule Brzycki | Brzycki (1993) | ±3.4%, 1-10 reps |
| Formule Mayhew | Mayhew et al. (1992) | > 10 reps |
| 3 phases apprentissage | Fitts & Posner (1967) | Cognitive → Associative → Autonome |
| Charge cognitive | Sweller (1988) | Pas de charge en phase cognitive |
| Feedback multimodal +28% | Huang et al. (2006) | Visuel + auditif > visuel seul |
| Focus externe | Wulf & Lewthwaite (2016) | Modèle OPTIMAL |

---

*Université Hassan 1er – Settat · Institut des Sciences du Sport · L3 Technologies du Sport · 2025-2026*
