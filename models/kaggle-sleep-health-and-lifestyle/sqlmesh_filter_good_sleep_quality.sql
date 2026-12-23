MODEL (
  name sqlmesh.filter_good_sleep_quality,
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
FROM sqlmesh.filter_non_normal_bmi
WHERE quality_of_sleep >= 6;
