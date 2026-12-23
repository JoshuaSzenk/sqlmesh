MODEL (
  name sqlmesh.football_match_outcomes,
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
  neutral,
  CASE
    WHEN home_score > away_score THEN 'HOME_WIN'
    WHEN away_score > home_score THEN 'AWAY_WIN'
    ELSE 'DRAW'
  END AS match_outcome
FROM sqlmesh.football_competitive_matches;
