MODEL (
  name sqlmesh.football_team_summary,
  kind FULL
);

SELECT
  team,
  COUNT(*) AS matches_played,
  COUNT(*) FILTER (WHERE result = 'WIN') AS wins,
  COUNT(*) FILTER (WHERE result = 'DRAW') AS draws,
  COUNT(*) FILTER (WHERE result = 'LOSS') AS losses,
  SUM(goals_for) AS goals_for,
  SUM(goals_against) AS goals_against
FROM sqlmesh.football_team_matches
GROUP BY team
ORDER BY matches_played DESC, wins DESC, team ASC;
