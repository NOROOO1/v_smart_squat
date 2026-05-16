# 📚 Mode Apprentissage - Documentation

## 🎯 Vue d'ensemble

Le **Mode Apprentissage** est un système complet d'entraînement au squat basé sur le protocole scientifique de 6 semaines (Stade Cognitif) décrit dans `Squat_VueSagittale_16_40.md`.

## ✅ Fonctionnalités implémentées

### 1. **Session Screen** ✅
- ✅ Correction de l'overflow (réduction des tailles de cartes)
- ✅ 2 cartes de mode : APPRENTISSAGE (vert) et ENTRAÎNEMENT (bleu)
- ✅ Navigation vers LearningModeScreen au clic sur APPRENTISSAGE

### 2. **Learning Mode Screen** ✅
- ✅ Design basé sur `instructions/7_si_appretisage/code.html`
- ✅ Header avec bouton retour + badge "SEMAINE X/6"
- ✅ Section Objectifs de la semaine (éditables)
- ✅ Section Paramètres de session (Séries, Reps, Repos du protocole MD)
- ✅ Section Charge de travail (message subtil au lieu d'icône poids)
- ✅ Section Seuil de réussite TET% avec barre de progression
- ✅ Bouton CTA "Démarrer la session technique"

### 3. **Modèle de données** ✅
- ✅ `WeekProgram` avec toutes les données du protocole
- ✅ 6 semaines du Stade Cognitif pré-configurées
- ✅ Objectifs éditables par semaine

### 4. **Service Learning** ✅
- ✅ Calcul TET% : `(erreurs détectées / total répétitions) × 100`
- ✅ Sauvegarde des séances dans Supabase
- ✅ Récupération du TET% actuel et historique
- ✅ Mise à jour de la progression utilisateur

### 5. **Base de données Supabase** ✅
- ✅ Table `learning_sessions` pour stocker les séances
- ✅ Table `user_learning_progress` pour suivre la progression
- ✅ Fonctions SQL pour calculer le TET% moyen et récent
- ✅ Indexes pour optimiser les performances

### 6. **Dashboard Integration** ✅
- ✅ Cellule TET% en haut affiche la valeur réelle depuis Supabase
- ✅ Chargement automatique des données TET% au démarrage
- ✅ Courbe TET% prête pour afficher l'historique

### 7. **Édition des objectifs** ✅
- ✅ Clic sur l'icône edit pour modifier un objectif
- ✅ Long press sur le texte pour éditer
- ✅ Dialogue de modification avec sauvegarde dans Supabase

## 📊 Protocole des 6 semaines

| Semaine | Séances | Séries | Reps | Tempo | Repos | Objectifs principaux |
|---------|---------|--------|------|-------|-------|---------------------|
| **S1** | 3 | 2 | 6-8 | 4-2-4 | 2 min | Descente contrôlée, Profondeur parallèle |
| **S2** | 3 | 3 | 8 | 4-2-3 | 90 sec | Stabilité talons, Contrôle lombaire |
| **S3** | 3 | 3 | 8-10 | 3-2-3 | 90 sec | Trajectoire verticale, Profondeur constante |
| **S4** | 3 | 3 | 10 | 3-1-3 | 90 sec | Coordination complète |
| **S5** | 3 | 3 | 10 | 3-1-3 | 75 sec | Automatisation pattern |
| **S6** | 3 | 3 | 10-12 | 3-1-2 | 75 sec | Validation stade cognitif |

**Seuil de réussite** : TET% ≤ 25% sur 3 séances consécutives

## 🔄 Flux utilisateur

```
1. Dashboard
   ↓ Clic "NOUVELLE SESSION"
2. Session Screen (2 cartes)
   ↓ Clic "APPRENTISSAGE"
3. Learning Mode Screen (Semaine 1/6)
   ↓ Affiche objectifs, paramètres, TET%
   ↓ Clic "DÉMARRER LA SESSION TECHNIQUE"
4. Session Active (TODO: à implémenter)
   ↓ Capture vidéo + analyse erreurs
5. Résultats
   ↓ Calcul TET% = (erreurs/reps) × 100
   ↓ Sauvegarde dans Supabase
6. Dashboard mis à jour
   ↓ Cellule TET% + Courbe actualisées
```

## 💾 Structure de la base de données

### Table `learning_sessions`
```sql
- id (UUID)
- user_id (UUID) → profiles(id)
- week_number (INT) : 1-6
- session_number (INT)
- series (INT)
- repetitions (INT)
- errors_detected (INT)
- tet_percentage (DECIMAL) : calculé automatiquement
- objectives (JSONB) : objectifs éditables
- tempo (VARCHAR)
- rest (VARCHAR)
- completed_at (TIMESTAMP)
- created_at (TIMESTAMP)
```

### Table `user_learning_progress`
```sql
- user_id (UUID) PRIMARY KEY
- current_week (INT) : 1-6
- current_session (INT)
- total_sessions_completed (INT)
- average_tet (DECIMAL)
- stage (VARCHAR) : 'cognitive'
- objectives_completed (JSONB)
- last_session_date (TIMESTAMP)
- updated_at (TIMESTAMP)
```

## 🎨 Design

### Couleurs
- **Vert apprentissage** : `#1D9E75`
- **Bleu entraînement** : `#378ADD`
- **Background** : `#0F131E`
- **Surface** : `#262A36`

### Composants clés
- **Badge semaine** : Background `#0f3322`, border `#1D9E75/30`
- **Barre TET%** : Vert avec ligne de seuil à 25%
- **Message charge** : "Focus technique - Analyse biomécanique en temps réel"

## 📝 Utilisation

### Pour l'utilisateur

1. **Démarrer une session d'apprentissage** :
   - Aller sur le Dashboard
   - Cliquer sur "NOUVELLE SESSION"
   - Sélectionner "APPRENTISSAGE"
   - Voir les objectifs de la semaine
   - Cliquer sur "DÉMARRER LA SESSION TECHNIQUE"

2. **Modifier les objectifs** :
   - Sur l'écran Learning Mode
   - Cliquer sur l'icône ✏️ à côté d'un objectif
   - Ou faire un long press sur le texte
   - Modifier dans le dialogue
   - Cliquer "Sauvegarder"

3. **Suivre sa progression** :
   - Le TET% s'affiche en haut du Dashboard
   - La courbe montre l'évolution sur 10 séances
   - Objectif : descendre sous 25%

### Pour le développeur

1. **Ajouter une nouvelle semaine** :
```dart
WeekProgram(
  weekNumber: 7,
  totalWeeks: 12,
  objectives: ['Objectif 1', 'Objectif 2'],
  series: 4,
  repetitions: '12',
  tempo: '3-0-2',
  rest: '60 sec',
  workload: 'Focus technique',
  tetThreshold: 20.0,
  sessionsPerWeek: 3,
)
```

2. **Sauvegarder une séance** :
```dart
await learningService.saveLearningSession(
  userId: userId,
  weekNumber: 1,
  sessionNumber: 1,
  series: 2,
  repetitions: 12,
  errorsDetected: 4,
  objectives: ['Objectif 1', 'Objectif 2'],
  tempo: '4-2-4',
  rest: '2 min',
);
```

3. **Récupérer le TET%** :
```dart
final latestTET = await learningService.getLatestTET(userId);
final avgTET = await learningService.getAverageTET(userId);
final history = await learningService.getTETHistory(userId: userId, limit: 10);
```

## 🚀 Prochaines étapes

### À implémenter
- [ ] Session Active Screen (capture vidéo + analyse)
- [ ] Détection des erreurs en temps réel
- [ ] Calcul automatique du TET% après chaque séance
- [ ] Graphique de la courbe TET% avec données réelles
- [ ] Notifications de progression
- [ ] Passage automatique à la semaine suivante
- [ ] Mode Entraînement (avec charge)

### Améliorations possibles
- [ ] Animations de progression
- [ ] Badges de réussite
- [ ] Comparaison avec d'autres utilisateurs
- [ ] Export des données
- [ ] Vidéos de démonstration par objectif

## 📚 Références

- **Protocole scientifique** : `instructions/Squat_VueSagittale_16_40.md`
- **Design de référence** : `instructions/7_si_appretisage/code.html`
- **Modèle de données** : `lib/models/week_program.dart`
- **Service** : `lib/services/learning_service.dart`
- **SQL** : `supabase_learning_sessions.sql`

## ✅ Checklist de validation

- [x] Overflow corrigé dans session_screen
- [x] Navigation APPRENTISSAGE → LearningModeScreen
- [x] Affichage des 6 semaines du protocole
- [x] Objectifs éditables
- [x] TET% affiché sur le dashboard
- [x] Sauvegarde dans Supabase
- [x] Calcul TET% fonctionnel
- [x] Message subtil au lieu d'icône poids
- [x] Design conforme à la maquette

---

**Version** : 1.0  
**Date** : 15/05/2026  
**Auteur** : Smart Squat Team
