-- MiSuperLiga - Database Schema Implementation
-- Este script crea todas las tablas, enums y políticas de seguridad (RLS).

-- 1. ENUMS (Tipos de datos personalizados)
CREATE TYPE user_role AS ENUM ('admin', 'scorer');
CREATE TYPE tournament_format AS ENUM ('league', 'bracket');
CREATE TYPE tournament_status AS ENUM ('upcoming', 'ongoing', 'finished');
CREATE TYPE match_status AS ENUM ('scheduled', 'live', 'finished', 'cancelled');
CREATE TYPE event_type AS ENUM ('goal', 'yellow_card', 'red_card', 'own_goal');

-- 2. TABLAS

-- Profiles: Extensión de auth.users
CREATE TABLE profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    full_name TEXT,
    avatar_url TEXT,
    role user_role DEFAULT 'admin',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

-- Leagues: La entidad raíz del SaaS
CREATE TABLE leagues (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    owner_id UUID REFERENCES profiles(id) ON DELETE SET NULL,
    name TEXT NOT NULL,
    slug TEXT UNIQUE NOT NULL,
    logo_url TEXT,
    city TEXT,
    settings JSONB DEFAULT '{}'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

-- Seasons
CREATE TABLE seasons (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    league_id UUID REFERENCES leagues(id) ON DELETE CASCADE NOT NULL,
    name TEXT NOT NULL,
    is_active BOOLEAN DEFAULT true,
    start_date DATE,
    end_date DATE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

-- Tournaments
CREATE TABLE tournaments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    season_id UUID REFERENCES seasons(id) ON DELETE CASCADE NOT NULL,
    name TEXT NOT NULL,
    format tournament_format DEFAULT 'league',
    status tournament_status DEFAULT 'upcoming',
    config JSONB DEFAULT '{}'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

-- Teams
CREATE TABLE teams (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    league_id UUID REFERENCES leagues(id) ON DELETE CASCADE NOT NULL,
    name TEXT NOT NULL,
    logo_url TEXT,
    coach_name TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

-- Players
CREATE TABLE players (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    league_id UUID REFERENCES leagues(id) ON DELETE CASCADE NOT NULL,
    full_name TEXT NOT NULL,
    dni TEXT,
    photo_url TEXT,
    birth_date DATE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

-- Tournament Teams (Junction)
CREATE TABLE tournament_teams (
    tournament_id UUID REFERENCES tournaments(id) ON DELETE CASCADE NOT NULL,
    team_id UUID REFERENCES teams(id) ON DELETE CASCADE NOT NULL,
    "group" TEXT,
    PRIMARY KEY (tournament_id, team_id)
);

-- Matches
CREATE TABLE matches (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tournament_id UUID REFERENCES tournaments(id) ON DELETE CASCADE NOT NULL,
    home_team_id UUID REFERENCES teams(id) ON DELETE SET NULL,
    away_team_id UUID REFERENCES teams(id) ON DELETE SET NULL,
    date TIMESTAMP WITH TIME ZONE,
    status match_status DEFAULT 'scheduled',
    home_score INTEGER DEFAULT 0,
    away_score INTEGER DEFAULT 0,
    round INTEGER,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

-- Match Events
CREATE TABLE match_events (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    match_id UUID REFERENCES matches(id) ON DELETE CASCADE NOT NULL,
    player_id UUID REFERENCES players(id) ON DELETE SET NULL,
    type event_type NOT NULL,
    minute INTEGER,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT TIMEZONE('utc'::text, NOW()) NOT NULL
);

-- 3. SEGURIDAD (Row Level Security - RLS)

-- Habilitar RLS en todas las tablas
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE leagues ENABLE ROW LEVEL SECURITY;
ALTER TABLE seasons ENABLE ROW LEVEL SECURITY;
ALTER TABLE tournaments ENABLE ROW LEVEL SECURITY;
ALTER TABLE teams ENABLE ROW LEVEL SECURITY;
ALTER TABLE players ENABLE ROW LEVEL SECURITY;
ALTER TABLE tournament_teams ENABLE ROW LEVEL SECURITY;
ALTER TABLE matches ENABLE ROW LEVEL SECURITY;
ALTER TABLE match_events ENABLE ROW LEVEL SECURITY;

-- POLÍTICAS

-- Profiles
CREATE POLICY "Public profiles are viewable by everyone." ON profiles FOR SELECT USING (true);
CREATE POLICY "Users can insert their own profile." ON profiles FOR INSERT WITH CHECK (auth.uid() = id);
CREATE POLICY "Users can update own profile." ON profiles FOR UPDATE USING (auth.uid() = id);

-- Leagues
CREATE POLICY "Leagues are viewable by everyone." ON leagues FOR SELECT USING (true);
CREATE POLICY "Owners can manage their leagues." ON leagues FOR ALL USING (auth.uid() = owner_id);

-- Helper function to check if user is admin or scorer of a league (simple version for MVP)
-- En el SaaS real, esta función sería más compleja verificando roles específicos.

-- Seasons
CREATE POLICY "Seasons are viewable by everyone." ON seasons FOR SELECT USING (true);
CREATE POLICY "League owners can manage seasons." ON seasons FOR ALL 
USING (EXISTS (SELECT 1 FROM leagues WHERE leagues.id = seasons.league_id AND leagues.owner_id = auth.uid()));

-- Tournaments
CREATE POLICY "Tournaments are viewable by everyone." ON tournaments FOR SELECT USING (true);
CREATE POLICY "League owners can manage tournaments." ON tournaments FOR ALL 
USING (EXISTS (
    SELECT 1 FROM seasons 
    JOIN leagues ON seasons.league_id = leagues.id 
    WHERE seasons.id = tournaments.season_id AND leagues.owner_id = auth.uid()
));

-- Teams
CREATE POLICY "Teams are viewable by everyone." ON teams FOR SELECT USING (true);
CREATE POLICY "League owners can manage teams." ON teams FOR ALL 
USING (EXISTS (SELECT 1 FROM leagues WHERE leagues.id = teams.league_id AND leagues.owner_id = auth.uid()));

-- Players
CREATE POLICY "Players are viewable by everyone." ON players FOR SELECT USING (true);
CREATE POLICY "League owners can manage players." ON players FOR ALL 
USING (EXISTS (SELECT 1 FROM leagues WHERE leagues.id = players.league_id AND leagues.owner_id = auth.uid()));

-- Matches
CREATE POLICY "Matches are viewable by everyone." ON matches FOR SELECT USING (true);
CREATE POLICY "League owners can manage matches." ON matches FOR ALL 
USING (EXISTS (
    SELECT 1 FROM tournaments 
    JOIN seasons ON tournaments.season_id = seasons.id
    JOIN leagues ON seasons.league_id = leagues.id 
    WHERE tournaments.id = matches.tournament_id AND leagues.owner_id = auth.uid()
));

-- 4. TRIGGERS

-- Función para crear automáticamente un perfil al registrarse un usuario
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger AS $$
BEGIN
  INSERT INTO public.profiles (id, full_name, avatar_url, role)
  VALUES (new.id, new.raw_user_meta_data->>'full_name', new.raw_user_meta_data->>'avatar_url', 'admin');
  RETURN new;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE PROCEDURE public.handle_new_user();
