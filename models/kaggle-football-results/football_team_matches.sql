MODEL (
  name sqlmesh.football_team_matches,
  kind FULL
);

SELECT
  match_date,
  tournament,
  city,
  country,
  neutral,
  home_team AS team,
  away_team AS opponent,
  TRUE AS is_home,
  home_score AS goals_for,
  away_score AS goals_against,
  CASE
    WHEN match_outcome = 'HOME_WIN' THEN 'WIN'
    WHEN match_outcome = 'AWAY_WIN' THEN 'LOSS'
    ELSE 'DRAW'
  END AS result
FROM sqlmesh.football_match_outcomes

UNION ALL

SELECT
  match_date,
  tournament,
  city,
  country,
  neutral,
  away_team AS team,
  home_team AS opponent,
  FALSE AS is_home,
  away_score AS goals_for,
  home_score AS goals_against,
  CASE
    WHEN match_outcome = 'AWAY_WIN' THEN 'WIN'
    WHEN match_outcome = 'HOME_WIN' THEN 'LOSS'
    ELSE 'DRAW'
  END AS result
FROM sqlmesh.football_match_outcomes;