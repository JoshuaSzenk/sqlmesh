MODEL (
  name sqlmesh.sqlmesh_age_over_29,
  kind FULL
);

SELECT
  person_id,
  gender,
  age,
  occupation,
  sleep_duration,
  quality_of_sleep,
  physical_activity_level,
  stress_level,
  bmi_category,
  blood_pressure
FROM raw.sleep_health_lifestyle
WHERE age > 29;

