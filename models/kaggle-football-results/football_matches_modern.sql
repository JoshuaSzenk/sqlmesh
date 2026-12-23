MODEL (
  name sqlmesh.football_matches_modern,
  kind FULL
);

SELECT
  match_date,
  home_team,
  away_team,
  home_score,
  away_score,
  tournament,
  city,
  country,
  neutral
FROM raw.football_results
WHERE match_date >= DATE '2000-01-01'
  AND home_score IS NOT NULL
  AND away_score IS NOT NULL;