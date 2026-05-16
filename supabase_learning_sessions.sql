-- Table pour stocker les séances d'apprentissage (Mode Apprentissage)
CREATE TABLE IF NOT EXISTS learning_sessions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  week_number INT NOT NULL,
  session_number INT NOT NULL,
  series INT NOT NULL,
  repetitions INT NOT NULL,
  errors_detected INT NOT NULL DEFAULT 0,
  tet_percentage DECIMAL(5,2) NOT NULL DEFAULT 0.0,
  objectives JSONB,
  tempo VARCHAR(20),
  rest VARCHAR(20),
  completed_at TIMESTAMP,
  created_at TIMESTAMP DEFAULT NOW(),
  
  CONSTRAINT valid_week CHECK (week_number >= 1 AND week_number <= 6),
  CONSTRAINT valid_session CHECK (session_number >= 1),
  CONSTRAINT valid_tet CHECK (tet_percentage >= 0 AND tet_percentage <= 100)
);

-- Index pour améliorer les performances de requête
CREATE INDEX IF NOT EXISTS idx_learning_sessions_user_id ON learning_sessions(user_id);
CREATE INDEX IF NOT EXISTS idx_learning_sessions_week ON learning_sessions(week_number);
CREATE INDEX IF NOT EXISTS idx_learning_sessions_created_at ON learning_sessions(created_at DESC);

-- Table pour stocker la progression de l'utilisateur dans le protocole
CREATE TABLE IF NOT EXISTS user_learning_progress (
  user_id UUID PRIMARY KEY REFERENCES profiles(id) ON DELETE CASCADE,
  current_week INT NOT NULL DEFAULT 1,
  current_session INT NOT NULL DEFAULT 1,
  total_sessions_completed INT NOT NULL DEFAULT 0,
  average_tet DECIMAL(5,2),
  stage VARCHAR(20) DEFAULT 'cognitive',
  objectives_completed JSONB,
  last_session_date TIMESTAMP,
  updated_at TIMESTAMP DEFAULT NOW(),
  
  CONSTRAINT valid_current_week CHECK (current_week >= 1 AND current_week <= 6)
);

-- Index pour user_learning_progress
CREATE INDEX IF NOT EXISTS idx_user_learning_progress_user_id ON user_learning_progress(user_id);

-- Fonction pour calculer le TET% moyen d'un utilisateur
CREATE OR REPLACE FUNCTION calculate_average_tet(p_user_id UUID)
RETURNS DECIMAL AS $$
DECLARE
  avg_tet DECIMAL;
BEGIN
  SELECT AVG(tet_percentage) INTO avg_tet
  FROM learning_sessions
  WHERE user_id = p_user_id;
  
  RETURN COALESCE(avg_tet, 0.0);
END;
$$ LANGUAGE plpgsql;

-- Fonction pour obtenir le dernier TET% d'un utilisateur
CREATE OR REPLACE FUNCTION get_latest_tet(p_user_id UUID)
RETURNS DECIMAL AS $$
DECLARE
  latest_tet DECIMAL;
BEGIN
  SELECT tet_percentage INTO latest_tet
  FROM learning_sessions
  WHERE user_id = p_user_id
  ORDER BY created_at DESC
  LIMIT 1;
  
  RETURN COALESCE(latest_tet, 0.0);
END;
$$ LANGUAGE plpgsql;

-- Commentaires pour documentation
COMMENT ON TABLE learning_sessions IS 'Stocke toutes les séances du mode apprentissage (poids de corps)';
COMMENT ON TABLE user_learning_progress IS 'Suit la progression de l''utilisateur dans le protocole de 6 semaines';
COMMENT ON COLUMN learning_sessions.tet_percentage IS 'Pourcentage d''erreurs techniques (TET%) calculé comme (erreurs/répétitions)*100';
COMMENT ON COLUMN learning_sessions.objectives IS 'Objectifs de la semaine au format JSON, éditables par l''utilisateur';
