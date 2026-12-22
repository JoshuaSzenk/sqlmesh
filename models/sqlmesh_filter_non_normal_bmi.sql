MODEL (
  name sqlmesh.filter_non_normal_bmi,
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
FROM sqlmesh.sqlmesh_age_over_29
WHERE LOWER(TRIM(bmi_category)) NOT IN ('normal', 'normal weight');
