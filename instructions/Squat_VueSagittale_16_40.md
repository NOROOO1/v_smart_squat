# 🏋️ Protocole d'Apprentissage Moteur du Squat — Vue Sagittale
### Population : 16 à 40 ans | Application Mobile | Poids de Corps Uniquement

> **Fondement théorique :** Fitts & Posner (1967) · Schmidt & Lee (2011) · Wulf & Lewthwaite (2016 — Théorie OPTIMAL)
> **Contrainte technique :** Détection d'erreurs limitée à la **vue sagittale** (profil latéral strict)

---

## 📌 Objectif du Protocole

Ce protocole guide un pratiquant de **16 à 40 ans** sans expérience préalable du squat à travers les **trois stades d'acquisition motrice** (Fitts & Posner, 1967), en utilisant **uniquement le poids du corps** et en analysant le mouvement **exclusivement depuis le plan sagittal** (vue de profil, axe antéro-postérieur).

### Pourquoi la vue sagittale ?

La vue sagittale est le plan de référence privilégié en biomécanique du squat car elle permet d'observer :

| Ce qui est visible en vue sagittale | Ce qui est INVISIBLE (hors scope) |
|---|---|
| ✅ Inclinaison du tronc (forward lean) | ❌ Valgus / varus du genou |
| ✅ Position de la colonne vertébrale (flexion lombaire) | ❌ Effondrement médial du pied |
| ✅ Décollement des talons | ❌ Rotation interne du fémur |
| ✅ Profondeur du squat (angle cuisse/sol) | ❌ Asymétrie gauche/droite |
| ✅ Position du genou par rapport au pied (translation antérieure) | ❌ Déséquilibre latéral |
| ✅ Trajectoire de descente/montée du centre de masse | ❌ Écart inter-pied |
| ✅ Angle cheville (dorsiflexion) | ❌ Rotation du bassin en plan frontal |

> **Conséquence directe sur l'app :** le système de détection, le feedback, les critères de passage et la priorité des erreurs sont **entièrement redéfinis** selon ce que la caméra en position latérale peut physiquement capturer et analyser.

---

## ⚡ Réponse Directe : 3 semaines sont-elles suffisantes ?

> **Non. 3 semaines sont insuffisantes, même avec une détection en vue sagittale optimisée.**

| Stade | Durée minimale réaliste (16–40 ans) | 3 semaines suffisent ? |
|---|---|---|
| Cognitif → Associatif | **4 à 6 semaines** (3×/sem) | ❌ Insuffisant |
| Associatif → Autonome | **8 à 14 semaines** supplémentaires | ❌ Impossible |
| **Cognitif → Autonome (complet)** | **12 à 20 semaines minimum** | ❌ Non |

**Justification scientifique :**
Schmidt & Lee (2011) établissent que l'automatisation d'un pattern moteur multi-articulaire nécessite **300 à 500 répétitions correctes** encodées. À 3×/semaine × 3 séries × 10 reps = **90 répétitions/semaine** → 3 semaines = 270 répétitions seulement, en dessous du seuil minimal, et ce avant même d'évaluer la qualité.

La vue sagittale ne réduit pas ce délai : elle **cible mieux** les erreurs détectables, mais le temps d'encodage neuromoteur reste incompressible.

---

## 🗺️ Vue d'Ensemble du Parcours Complet

```
SEMAINES 1–6          SEMAINES 7–18          SEMAINES 19–28+
┌─────────────────┐   ┌──────────────────┐   ┌──────────────────┐
│  STADE COGNITIF │──▶│ STADE ASSOCIATIF │──▶│  STADE AUTONOME  │
│   (Débutant)    │   │ (Intermédiaire)  │   │    (Expert       │
│                 │   │                  │   │     Loisir)      │
└─────────────────┘   └──────────────────┘   └──────────────────┘
   ~6 semaines            ~12 semaines            ~10 semaines+
   (min. 4 sem.)          (min. 8 sem.)           (continu)

         DURÉE TOTALE RÉALISTE : 20 à 28 semaines (~5 à 7 mois)
```

---

## 🎯 Référentiel d'Erreurs — Vue Sagittale Uniquement

### Définition des points anatomiques trackés en vue sagittale

```
VUE SAGITTALE — Points de référence détectés par l'app :

        [Tête]
          |
      [Épaule] ──── Point A
          |
      [Hanche] ──── Point B  (référence angle tronc)
          |
       [Genou] ──── Point C  (référence translation antérieure)
          |
      [Cheville] ── Point D  (référence dorsiflexion / talon)
          |
       [Orteil] ─── Point E  (ligne de référence genou/orteil)
```

### Arbre de priorité des erreurs — Vue sagittale

```
PRIORITÉ 1 — ERREURS STRUCTURELLES (risque blessure immédiat)
┌──────────────────────────────────────────────────────────┐
│ E1 — Flexion lombaire excessive (butt wink)              │
│      → courbure lombaire inversée en bas du squat        │
│      → détecté : angle colonne vertébrale > seuil        │
│                                                          │
│ E2 — Décollement des talons                              │
│      → Point D quitte le sol                             │
│      → détecté : déplacement vertical du talon > 0       │
└──────────────────────────────────────────────────────────┘

PRIORITÉ 2 — ERREURS TECHNIQUES MAJEURES
┌──────────────────────────────────────────────────────────┐
│ E3 — Inclinaison excessive du tronc (forward lean)       │
│      → angle B (hanche-épaule) / vertical > 45°         │
│      → détecté : angle A-B par rapport à la verticale    │
│                                                          │
│ E4 — Profondeur insuffisante (demi-squat)                │
│      → cuisse non parallèle au sol en point bas          │
│      → détecté : angle B-C-D < 90° non atteint          │
└──────────────────────────────────────────────────────────┘

PRIORITÉ 3 — ERREURS DE COORDINATION
┌──────────────────────────────────────────────────────────┐
│ E5 — Translation antérieure excessive du genou           │
│      → genou (Point C) dépasse l'orteil (Point E)        │
│      → détecté : projection horizontale C > E            │
│                                                          │
│ E6 — Trajectoire non-verticale du centre de masse        │
│      → déplacement horizontal excessif lors descente     │
│      → détecté : déplacement point B > seuil horizontal  │
└──────────────────────────────────────────────────────────┘

⚠️  ERREURS NON DÉTECTABLES EN VUE SAGITTALE (hors scope app)
┌──────────────────────────────────────────────────────────┐
│ — Valgus / varus du genou → nécessite vue frontale       │
│ — Asymétrie gauche/droite → nécessite vue frontale       │
│ — Rotation interne fémur  → nécessite vue frontale       │
└──────────────────────────────────────────────────────────┘
```

---

## 🔵 STADE 1 — Cognitif (Débutant)

### Durée : Semaines 1 à 6 (minimum 4 semaines)

**Objectif sagittal :** le pratiquant apprend à contrôler les **deux axes visibles en profil** — la verticalité du tronc et la stabilité des talons au sol. Ce sont les deux erreurs les plus fréquentes et les plus impactantes que la vue sagittale peut détecter et corriger.

**Ce que le pratiquant ressent :** forte demande attentionnelle sur l'équilibre antéro-postérieur, sensation de "tomber en arrière" lors des premières tentatives de profondeur avec talons au sol.

### Prescription hebdomadaire

| Semaine | Séances/sem | Séries | Répétitions | Tempo | Repos entre séries |
|---|---|---|---|---|---|
| S1 | 3 | 2 | 6–8 | 4-2-4 | 2 min |
| S2 | 3 | 3 | 8 | 4-2-3 | 90 sec |
| S3 | 3 | 3 | 8–10 | 3-2-3 | 90 sec |
| S4 | 3 | 3 | 10 | 3-1-3 | 90 sec |
| S5 | 3 | 3 | 10 | 3-1-3 | 75 sec |
| S6 | 3 | 3 | 10–12 | 3-1-2 | 75 sec |

> **Tempo lu comme :** Descente (sec) – Maintien bas (sec) – Montée (sec)
> Ex : 4-2-4 = descendre en 4 secondes, tenir 2 secondes en bas, remonter en 4 secondes

**Justification du tempo lent au stade cognitif :**
Le tempo lent augmente le temps sous tension dans les zones critiques (milieu et bas de descente) où les erreurs sagittales E1 (butt wink) et E2 (talon) apparaissent. Il permet à l'app de **capturer des frames stables** pour l'analyse angulaire, et force le pratiquant à sentir les compensations avant qu'elles ne deviennent automatiques (Wulf & Lewthwaite, 2016).

### Règle de feedback — Stade Cognitif (Vue Sagittale)

```
APP : analyse frame par frame sur le plan sagittal
      → détecte E1, E2, E3, E4, E5, E6
      → signale UNE SEULE erreur par série

ORDRE DE PRIORITÉ DU FEEDBACK :
  1er → E2 (décollement talon) : visible immédiatement, correction rapide
  2e  → E1 (butt wink)        : visible en bas du squat, risque lombaire
  3e  → E3 (forward lean)     : visible sur toute la descente
  4e  → E4 (profondeur)       : visible au point bas
  5e  → E5 (genou/orteil)     : visible au point bas
  6e  → E6 (trajectoire CoM)  : visible sur toute la répétition

Pourquoi commencer par le talon (E2) ?
→ C'est l'erreur sagittale la plus objectivement mesurable (binaire :
  talon au sol ou non), la plus rapide à corriger (mobilité cheville),
  et elle conditionne toutes les autres erreurs en cascade.
  Un talon décollé génère automatiquement un forward lean (E3) et
  une flexion lombaire (E1). Corriger E2 résout partiellement E1 et E3.
```

### Critères de passage au Stade 2 — Vue Sagittale

✅ **E2 absent** (talons au sol) sur **100% des répétitions** pendant **3 séances consécutives**
✅ **E1 absent** (pas de butt wink) sur **≥ 8 répétitions/série** pendant **3 séances consécutives**
✅ **E4 résolu** : profondeur ≥ cuisse parallèle au sol sur **≥ 8 répétitions/série**
✅ **E3 acceptable** : angle tronc/vertical ≤ 45° au point bas

> **Note importante :** le valgus (non détectable en sagittal) n'est PAS un critère de passage dans cette version de l'app. Ce biais doit être documenté dans les limites du système.

---

## 🟡 STADE 2 — Associatif (Intermédiaire)

### Durée : Semaines 7 à 18 (minimum 8 semaines)

**Objectif sagittal :** affiner le contrôle de la **trajectoire du centre de masse** (E6) et réduire la **translation antérieure du genou** (E5), deux erreurs de coordination visibles en profil qui ne disparaissent qu'après consolidation des erreurs de priorité 1 et 2.

**Ce que le pratiquant ressent :** il commence à sentir la différence entre une bonne et une mauvaise descente, il anticipe la sensation de butt wink avant même que l'app le signale.

### Progression sur 12 semaines

#### Phase A — Consolidation sagittale (Sem. 7–10)

| Semaine | Séances/sem | Séries | Répétitions | Tempo | Repos |
|---|---|---|---|---|---|
| S7 | 3 | 3 | 10–12 | 3-1-2 | 75 sec |
| S8 | 3 | 4 | 10 | 3-1-2 | 75 sec |
| S9 | 3 | 4 | 12 | 2-1-2 | 60 sec |
| S10 | 3–4 | 4 | 12–15 | 2-1-2 | 60 sec |

**Focus sagittal Phase A :** l'app cible désormais **E5 et E6** (les erreurs de coordination), après résolution des erreurs structurelles. Le travail de profondeur progressive (tempo 2-1-2) permet d'affiner l'angle de dorsiflexion de la cheville visible en vue sagittale.

#### Phase B — Variabilité sagittale (Sem. 11–15)

> **Principe de variabilité de Schmidt (2011) :** introduire des variantes qui modifient les paramètres sagittaux visibles (angle tronc, profondeur, tempo) consolide un schéma moteur plus robuste.

| Semaine | Variante | Paramètre sagittal travaillé | Séries | Reps | Repos |
|---|---|---|---|---|---|
| S11 | Squat pause 3 sec en bas | Maintien posture au point critique E1/E4 | 4 | 8–10 | 75 sec |
| S12 | Squat tempo lent descente (5 sec) | Contrôle excentrique trajectoire CoM (E6) | 4 | 6–8 | 90 sec |
| S13 | Squat avec regard fixe (point fixe mur) | Réduction forward lean E3 par feedback visuel | 4 | 10 | 60 sec |
| S14 | Squat montée explosive | Contrôle trajectoire à vitesse élevée (E6 sous stress) | 4 | 10 | 60 sec |
| S15 | Session bilan — squat classique (tempo 2-1-2) | Évaluation complète des 6 erreurs sagittales | 4 | 12–15 | 60 sec |

> **Pourquoi "regard fixe" (S13) est une variante sagittale pertinente ?**
> La position de la tête influe directement sur l'inclinaison du tronc observable en vue sagittale (chaîne cervico-dorsale). Un regard trop bas accentue la flexion thoracique et le forward lean (E3). Visible et quantifiable en profil.

#### Phase C — Consolidation finale (Sem. 16–18)

| Semaine | Séances/sem | Séries | Répétitions | Tempo | Repos |
|---|---|---|---|---|---|
| S16 | 4 | 4 | 12–15 | 2-1-2 | 60 sec |
| S17 | 4 | 4 | 15 | 2-0-2 | 50 sec |
| S18 | 4 | 4–5 | 15 | 2-0-2 | 50 sec |

### Règle de feedback — Stade Associatif (Vue Sagittale)

```
APP : feedback récapitulatif POST-SÉRIE
      → affiche les 2 erreurs sagittales les plus fréquentes de la série
      → score visuel : "X/10 répétitions sans erreur sagittale"
      → indique le frame exact où l'erreur a été détectée (replay vidéo)

Pourquoi post-série en sagittal ?
Winstein & Schmidt (1990) : le feedback différé force l'apprenant
à construire une représentation interne du mouvement correct.
En vue sagittale, le replay vidéo post-série est particulièrement
puissant car le pratiquant peut comparer sa perception interne
avec l'image réelle du profil — confrontation proprioception/vision.
```

### Critères de passage au Stade 3 — Vue Sagittale

✅ **E1 + E2 absents** sur **100% des répétitions** pendant **5 séances consécutives**
✅ **E3 ≤ 30°** (angle tronc/vertical) au point bas sur **≥ 9/10 répétitions**
✅ **E5 absent** (genou ne dépasse pas l'orteil de façon excessive) sur **≥ 9/10 répétitions**
✅ **E6 acceptable** : trajectoire du centre de masse quasi-verticale (déplacement horizontal < seuil)
✅ Pattern maintenu sur **variante pause ET tempo lent**

---

## 🟢 STADE 3 — Autonome (Expert Loisir)

### Durée : Semaines 19 à 28+ (phase continue)

**Objectif sagittal :** le pattern est automatisé sur le plan sagittal. L'app passe en **mode monitoring de régression** — elle détecte si des erreurs sagittales réapparaissent sous fatigue ou lors de variantes avancées.

**Ce que le pratiquant ressent :** il visualise mentalement son propre profil pendant l'exécution, il corrige intuitivement avant même que l'app signale une erreur.

### Prescription Stade Autonome

| Semaine | Séances/sem | Séries | Répétitions | Tempo | Repos |
|---|---|---|---|---|---|
| S19–21 | 4 | 4–5 | 15–20 | 2-0-1 | 45–60 sec |
| S22–25 | 4 | 5 | 20 ou AMRAP | Libre | 45 sec |
| S26+ | 4 | 4–5 | AMRAP / circuits | Libre | 30–45 sec |

**Variantes disponibles — compatibles vue sagittale :**

| Variante | Erreur sagittale surveillée | Seuil de régression |
|---|---|---|
| Squat pause profond (5 sec bas) | E1 (butt wink sous maintien prolongé) | > 1 occurrence / série |
| Squat tempo ultra-lent (6-2-6) | E6 (trajectoire CoM sous contrôle extrême) | Déviation > seuil |
| Squat montée explosive | E3 (forward lean sous puissance) | Angle > 50° |
| Squat sur plan incliné (talons surélevés) | E2 + E4 (profondeur maximale sans décollement) | E2 doit rester = 0 |

> **Note — Pistol squat et bulgare :** ces variantes unilatérales nécessitent idéalement une **vue frontale complémentaire** pour détecter les compensations latérales. En vue sagittale seule, l'app peut surveiller E1, E2, E3, E4 sur le membre en appui, mais ne peut pas valider l'équilibre médio-latéral. À documenter dans les limites.

### Règle de feedback — Stade Autonome (Vue Sagittale)

```
APP : rapport de séance (fin de session uniquement)
      → score global sagittal sur l'ensemble de la séance
      → alerte régression si E1 ou E2 réapparaissent (seuil : 2 fois/séance)
      → graphique de progression : évolution des 6 erreurs sagittales sur 4 semaines
      → comparaison avec médiane des 10 dernières séances

Objectif : l'app ne corrige plus, elle monitore.
Le pratiquant est devenu son propre analyste en vue sagittale.
```

---

## 📊 Tableau Récapitulatif — Vue Sagittale

| Stade | Semaines | Durée | Séances/sem | Séries | Reps | Tempo | Repos | Erreurs ciblées | Feedback |
|---|---|---|---|---|---|---|---|---|---|
| **Cognitif** | S1–S6 | 6 sem. | 3 | 2→3 | 6→12 | 4-2-4 → 3-1-2 | 2min → 75sec | E2 → E1 → E3 → E4 | Immédiat, 1 erreur/série |
| **Associatif** | S7–S18 | 12 sem. | 3→4 | 3→5 | 10→15 | 3-1-2 → 2-0-2 | 75sec → 50sec | E5 → E6 (affinement) | Post-série + replay vidéo |
| **Autonome** | S19–S28+ | 10+ sem. | 4 | 4–5 | 15→AMRAP | Libre | 30–60sec | Monitoring E1+E2 régression | Rapport de séance |
| **TOTAL** | **S1–S28** | **~7 mois** | — | — | — | — | — | 6 erreurs sagittales | Adaptatif par stade |

---

## ⚠️ Limites du Système — Vue Sagittale Seule

Ces limites doivent être **documentées dans l'application** et communiquées à l'utilisateur :

**Limite 1 — Valgus non détectable**
Le valgus du genou (erreur la plus fréquente chez les 16–40 ans, particulièrement les femmes en raison de l'angle Q plus élevé) est **invisible en vue sagittale**. L'app ne peut pas garantir la sécurité du genou en plan frontal.

**Limite 2 — Asymétries non détectables**
Toute asymétrie gauche/droite (blessure ancienne, déséquilibre musculaire) est invisible de profil. Le Single-Leg Squat (SLS), outil clinique de référence pour les asymétries (Agresta et al., 2017), nécessite une vue frontale.

**Limite 3 — Rotation du bassin non détectable**
Une antéversion ou rétroversion excessive du bassin peut être partiellement inférée depuis le profil (E1 = butt wink est lié à la rétroversion), mais une rotation axiale du bassin est totalement invisible en sagittal.

**Recommandation pour l'app :**
```
Afficher un avertissement à l'utilisateur :
"Cette analyse couvre uniquement le plan sagittal (vue de profil).
Pour une évaluation complète incluant l'alignement du genou
et les asymétries, une vue frontale supplémentaire est recommandée."
```

---

## 🔬 Références Scientifiques (APA 7e)

Agresta, C. E., Church, C., Henley, J., Duer, T., & O'Brien, K. (2017). Single-leg squat performance in active adolescents aged 8–17 years. *Journal of Strength and Conditioning Research, 31*(5), 1187–1191. https://doi.org/10.1519/JSC.0000000000001601

Fitts, P. M., & Posner, M. I. (1967). *Human performance*. Brooks/Cole.

Panero, E., Gastaldi, L., & Rapp, W. (2017). Two-segment foot model for the biomechanical analysis of squat. *Journal of Healthcare Engineering*. https://doi.org/10.1155/2017/9652948

Schmidt, R. A., & Lee, T. D. (2011). *Motor control and learning: A behavioral emphasis* (5th ed.). Human Kinetics.

Shea, C. H., & Kohl, R. M. (1990). Specificity and variability of practice. *Research Quarterly for Exercise and Sport, 61*(2), 169–177.

Walker, M. P., & Stickgold, R. (2004). Sleep-dependent learning and memory consolidation. *Neuron, 44*(1), 121–133. https://doi.org/10.1016/j.neuron.2004.08.031

Winstein, C. J., & Schmidt, R. A. (1990). Reduced frequency of knowledge of results enhances motor skill learning. *Journal of Experimental Psychology: Learning, Memory, and Cognition, 16*(4), 677–691.

Wulf, G., & Lewthwaite, R. (2016). Optimizing performance through intrinsic motivation and attention for learning: The OPTIMAL theory of motor learning. *Psychonomic Bulletin & Review, 23*(5), 1382–1414. https://doi.org/10.3758/s13423-015-0999-9

---

## 📁 Structure du Projet Application

```
squat-sagittal-app/
├── README.md                             ← Ce fichier
├── protocol/
│   ├── stage_1_cognitive_sagittal.json   ← S1–S6 : séries, reps, tempo, repos
│   ├── stage_2_associative_sagittal.json ← S7–S18 : phases A/B/C + variantes sagittales
│   └── stage_3_autonomous_sagittal.json  ← S19+ : monitoring régression
├── detection/
│   ├── keypoints_sagittal.json           ← Points anatomiques : A(épaule) B(hanche) C(genou) D(cheville) E(orteil)
│   ├── error_definitions_sagittal.json   ← E1 à E6 : seuils angulaires et règles de détection
│   └── error_priority_tree_sagittal.md   ← Arbre de priorité feedback par stade
├── feedback/
│   ├── stage1_rules.md                   ← 1 erreur/série, immédiat, ordre E2>E1>E3>E4>E5>E6
│   ├── stage2_rules.md                   ← Post-série, récapitulatif + replay vidéo
│   └── stage3_rules.md                   ← Rapport de séance, monitoring régression
├── assessment/
│   ├── transition_criteria_sagittal.md   ← Critères de passage S1→S2→S3 en vue sagittale
│   └── system_limitations.md            ← Valgus, asymétries, rotation : hors scope
└── references/
    └── bibliography_APA7.md             ← Références complètes
```

---

*Protocole établi sur la base de la littérature en biomécanique du squat et apprentissage moteur.
Version 2.0 — Vue sagittale uniquement — Population cible : 16–40 ans, pratique loisir, poids de corps.*
