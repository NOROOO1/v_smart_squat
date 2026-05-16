-- =============================================
-- Migration SQL pour Smart Squat App
-- Création des tables et policies RLS
-- =============================================

-- Table principale pour les profils (athlètes et coachs)
CREATE TABLE IF NOT EXISTS profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  type TEXT NOT NULL CHECK (type IN ('athlete', 'coach')),
  nom TEXT,
  prenom TEXT,
  email TEXT,
  age INTEGER,
  poids REAL,
  taille REAL,
  genre TEXT CHECK (genre IN ('HOMME', 'FEMME')),
  experience TEXT CHECK (experience IN ('Débutant', 'Intermédiaire', 'Avancé')),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Table spécifique pour les coachs
CREATE TABLE IF NOT EXISTS coach_profiles (
  user_id UUID PRIMARY KEY REFERENCES profiles(id) ON DELETE CASCADE,
  experience_years INTEGER,
  specialties TEXT,
  credentials TEXT,
  clients TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable Row Level Security
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE coach_profiles ENABLE ROW LEVEL SECURITY;

-- =============================================
-- ROW LEVEL SECURITY POLICIES
-- =============================================

-- Policies pour la table profiles
CREATE POLICY "Users can view own profile" ON profiles
  FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Users can insert own profile" ON profiles
  FOR INSERT WITH CHECK (auth.uid() = id);

CREATE POLICY "Users can update own profile" ON profiles
  FOR UPDATE USING (auth.uid() = id);

-- Policies pour la table coach_profiles
CREATE POLICY "Coaches can view own profile" ON coach_profiles
  FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Coaches can insert own profile" ON coach_profiles
  FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Coaches can update own profile" ON coach_profiles
  FOR UPDATE USING (auth.uid() = user_id);

-- =============================================
-- TRIGGERS pour mettre à jour updated_at
-- =============================================

-- Trigger pour profiles
CREATE OR REPLACE FUNCTION handle_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER handle_profiles_updated_at
  BEFORE UPDATE ON profiles
  FOR EACH ROW
  EXECUTE FUNCTION handle_updated_at();

-- Trigger pour coach_profiles
CREATE TRIGGER handle_coach_profiles_updated_at
  BEFORE UPDATE ON coach_profiles
  FOR EACH ROW
  EXECUTE FUNCTION handle_updated_at();

-- =============================================
-- Vérification des tables créées
-- =============================================

-- Vérifier si les tables existent
SELECT 'profiles' as table_name, EXISTS (
  SELECT FROM information_schema.tables 
  WHERE table_schema = 'public' 
  AND table_name = 'profiles'
) as exists;

SELECT 'coach_profiles' as table_name, EXISTS (
  SELECT FROM information_schema.tables 
  WHERE table_schema = 'public' 
  AND table_name = 'coach_profiles'
) as exists;

-- =============================================
-- Exemple d'insertion (pour test)
-- =============================================

-- Exemple d'insertion d'un profil athlète
-- INSERT INTO profiles (id, type, nom, prenom, email, age, poids, taille, genre, experience)
-- VALUES (
--   auth.uid(),
--   'athlete',
--   'Test',
--   'Athlète',
--   'test@example.com',
--   25,
--   75.5,
--   180,
--   'HOMME',
--   'Débutant'
-- );

-- Exemple d'insertion d'un profil coach
-- INSERT INTO profiles (id, type, nom, prenom, email, experience)
-- VALUES (
--   auth.uid(),
--   'coach',
--   'Test',
--   'Coach',
--   'coach@example.com',
--   'Avancé'
-- );

-- INSERT INTO coach_profiles (user_id, experience_years, specialties, credentials)
-- VALUES (
--   auth.uid(),
--   5,
--   'Force, Hypertrophie, Préparation physique',
--   'Certifié CrossFit Level 1, Diplôme STAPS'
-- );