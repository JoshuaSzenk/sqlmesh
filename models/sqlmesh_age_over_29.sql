MODEL (
  name sqlmesh.sqlmesh_age_over_29,
  kind FULL
);

SELECT
  "Person ID" AS person_id,
  "Gender" AS gender,
  "Age" AS age,
  "Occupation" AS occupation,
  "Sleep Duration" AS sleep_duration,
  "Quality of Sleep" AS quality_of_sleep,
  "Physical Activity Level" AS physical_activity_level,
  "Stress Level" AS stress_level,
  "BMI Category" AS bmi_category,
  "Blood Pressure" AS blood_pressure
FROM raw.sleep_health_lifestyle
WHERE "Age" > 29;
