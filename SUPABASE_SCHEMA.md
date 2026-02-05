# Supabase Database Schema (MVP)

Documentación de los modelos y campos para la base de datos de **MiSuperLiga**.

## Tablas del Sistema

### 1. `profiles`
Extensión de `auth.users` para manejar roles y datos adicionales del usuario.
- `id` (uuid, PK): Referencia a `auth.users.id`.
- `full_name` (text): Nombre completo.
- `avatar_url` (text): URL de la imagen de perfil.
- `role` (enum): `admin`, `scorer` (capturista).
- `created_at` (timestamp).

### 2. `leagues`
Representa una liga u organización.
- `id` (uuid, PK).
- `owner_id` (uuid, FK): Referencia a `profiles.id`.
- `name` (text): Nombre de la liga.
- `slug` (text, unique): Identificador para URL pública (ej: `liga-mx`).
- `logo_url` (text).
- `city` (text).
- `settings` (jsonb): Configuración general (ej: colores, reglas globales).
- `created_at` (timestamp).

### 3. `seasons`
Temporadas dentro de una liga (ej: "Apertura 2024").
- `id` (uuid, PK).
- `league_id` (uuid, FK): Referencia a `leagues.id`.
- `name` (text).
- `is_active` (boolean): Solo una temporada activa por liga idealmente.
- `start_date` (date).
- `end_date` (date).

### 4. `tournaments`
Competiciones específicas dentro de una temporada (ej: "Torneo de Copa", "Liga Estelar").
- `id` (uuid, PK).
- `season_id` (uuid, FK): Referencia a `seasons.id`.
- `name` (text).
- `format` (enum): `league` (todos contra todos), `bracket` (eliminación directa).
- `status` (enum): `upcoming`, `ongoing`, `finished`.
- `config` (jsonb): Reglas específicas (puntos por victoria, etc.).

### 5. `teams`
Equipos registrados en la liga.
- `id` (uuid, PK).
- `league_id` (uuid, FK): Referencia a `leagues.id`.
- `name` (text).
- `logo_url` (text).
- `coach_name` (text).

### 6. `players`
Jugadores registrados en la liga.
- `id` (uuid, PK).
- `league_id` (uuid, FK): Referencia a `leagues.id`.
- `full_name` (text).
- `dni` (text): Identificación oficial si se requiere.
- `photo_url` (text).
- `birth_date` (date).

### 7. `tournament_teams` (Junction)
Asociación de equipos a torneos específicos.
- `tournament_id` (uuid, FK).
- `team_id` (uuid, FK).
- `group` (text): Para torneos con grupos (ej: "Grupo A").

### 8. `matches`
Calendario de juegos.
- `id` (uuid, PK).
- `tournament_id` (uuid, FK).
- `home_team_id` (uuid, FK).
- `away_team_id` (uuid, FK).
- `date` (timestamp).
- `status` (enum): `scheduled`, `live`, `finished`, `cancelled`.
- `home_score` (int): default 0.
- `away_score` (int): default 0.
- `round` (int): Número de jornada o fase.

### 9. `match_events`
Eventos detallados del partido (goles, tarjetas).
- `id` (uuid, PK).
- `match_id` (uuid, FK).
- `player_id` (uuid, FK).
- `type` (enum): `goal`, `yellow_card`, `red_card`, `own_goal`.
- `minute` (int).

---

## Lógica de Multi-tenencia (SaaS)

Esta estructura está diseñada para funcionar como un SaaS (Software as a Service) mediante el modelo de **"Shared Database, Shared Schema"**:

1.  **Entidad Raíz (Tenant):** La tabla `leagues` actúa como el contenedor principal. Todo el contenido creado (equipos, jugadores, torneos) pertenece a una liga específica.
2.  **Aislamiento de Datos:** Se implementará mediante **Row Level Security (RLS)** en Supabase.
    *   `auth.uid()` se compara con el `owner_id` de la liga para permisos de escritura.
    *   Para los "Scorers" (capturistas), se usará una tabla intermedia de permisos o el campo `role` en `profiles`.
3.  **URLs Personalizadas:** El campo `slug` permite que cada organización tenga su propia identidad visual y acceso público independiente.
4.  **Escalabilidad a Futuro:**
    *   Para monetización, se puede añadir una tabla `subscriptions` vinculada a `leagues` para controlar qué funcionalidades están activas según el plan del cliente.
