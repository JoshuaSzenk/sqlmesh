MODEL (
  name sqlmesh.football_competitive_matches,
  kind FULL
);

SELECT
  match_date,
  TRIM(home_team) AS home_team,
  TRIM(away_team) AS away_team,
  home_score,
  away_score,
  TRIM(tournament) AS tournament,
  TRIM(city) AS city,
  TRIM(country) AS country,
  neutral
FROM sqlmesh.football_matches_modern
WHERE TRIM(tournament) <> ''
  AND LOWER(TRIM(tournament)) <> 'friendly';
