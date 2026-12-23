MODEL (
  name sqlmesh.occupation_counts,
  kind FULL
);

WITH counts_by_occupation AS (
  SELECT
    occupation,
    COUNT(*) AS anzahl
  FROM sqlmesh.filter_good_sleep_quality
  GROUP BY occupation
)
SELECT
  occupation,
  anzahl
FROM counts_by_occupation
ORDER BY anzahl DESC, occupation;
