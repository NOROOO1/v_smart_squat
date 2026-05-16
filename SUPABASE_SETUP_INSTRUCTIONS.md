# 📊 Instructions de Configuration Supabase

## ✅ Étape 1 : Exécuter le script SQL

1. **Ouvrez votre dashboard Supabase** :
   - Allez sur : https://wgiryuyvfurqispjbhhz.supabase.co

2. **Accédez au SQL Editor** :
   - Dans le menu de gauche, cliquez sur **SQL Editor**
   - Ou allez directement sur : https://supabase.com/dashboard/project/wgiryuyvfurqispjbhhz/sql

3. **Copiez le contenu du fichier** `supabase_migration.sql`

4. **Collez-le dans l'éditeur SQL**

5. **Cliquez sur "Run"** (bouton en bas à droite)

6. **Vérifiez que les tables sont créées** :
   - Allez dans **Table Editor** (menu gauche)
   - Vous devriez voir :
     - ✅ `profiles`
     - ✅ `coach_profiles`

---

## 🔐 Configuration actuelle de votre app

Votre fichier `main.dart` est déjà configuré avec :

```dart
url: 'https://wgiryuyvfurqispjbhhz.supabase.co'
anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...'
```

✅ **Aucune modification nécessaire dans le code Flutter !**

---

## 📋 Structure des tables créées

### Table `profiles`
| Colonne | Type | Description |
|---------|------|-------------|
| `id` | UUID | ID utilisateur (référence auth.users) |
| `type` | TEXT | 'athlete' ou 'coach' |
| `nom` | TEXT | Nom de famille |
| `prenom` | TEXT | Prénom |
| `email` | TEXT | Email |
| `age` | INTEGER | Âge |
| `poids` | REAL | Poids en kg |
| `taille` | REAL | Taille en cm |
| `genre` | TEXT | 'HOMME' ou 'FEMME' |
| `experience` | TEXT | 'Débutant', 'Intermédiaire', 'Avancé' |
| `created_at` | TIMESTAMP | Date de création |
| `updated_at` | TIMESTAMP | Date de mise à jour |

### Table `coach_profiles`
| Colonne | Type | Description |
|---------|------|-------------|
| `user_id` | UUID | ID utilisateur (référence profiles) |
| `experience_years` | INTEGER | Années d'expérience |
| `specialties` | TEXT | Spécialités du coach |
| `credentials` | TEXT | Certifications |
| `clients` | TEXT | Liste des clients |
| `created_at` | TIMESTAMP | Date de création |
| `updated_at` | TIMESTAMP | Date de mise à jour |

---

## 🔒 Sécurité (Row Level Security)

Les policies RLS sont activées pour garantir que :
- ✅ Chaque utilisateur ne peut voir que **son propre profil**
- ✅ Chaque utilisateur ne peut modifier que **son propre profil**
- ✅ Les données sont protégées au niveau de la base de données

---

## 🧪 Test de la configuration

Après avoir exécuté le script SQL :

1. **Lancez votre app Flutter** :
   ```bash
   flutter run
   ```

2. **Créez un compte** via l'écran de registration

3. **Complétez le profil** dans ProfileSetupScreen

4. **Vérifiez dans Supabase** :
   - Allez dans **Table Editor** > **profiles**
   - Vous devriez voir votre profil créé !

---

## ❓ En cas de problème

### Erreur "relation does not exist"
➡️ Les tables n'ont pas été créées. Réexécutez le script SQL.

### Erreur "permission denied"
➡️ Les policies RLS bloquent l'accès. Vérifiez que l'utilisateur est bien authentifié.

### Erreur "duplicate key value"
➡️ Un profil existe déjà pour cet utilisateur. Utilisez UPDATE au lieu de INSERT.

---

## 📞 Support

Si vous rencontrez des problèmes :
1. Vérifiez les logs dans le SQL Editor
2. Consultez la documentation Supabase : https://supabase.com/docs
3. Vérifiez les logs Flutter avec `flutter logs`
