# Dataset hochladen & Docker-Compose-Setup (PostgreSQL 18 + pgAdmin 4)

Dokumentation aller bisherigen Schritte im Repository `sqlmesh` (Stand: 22. Dezember 2026).

## 1. Ausgangslage & Datenset
- **Rohdaten-Datei:** von Kaggle - Sleep Health and Lifestyle Dataset
- **Spaltenanzahl:** **10 Spalten**
- **Spalten im CSV:**
  1. `Person ID`
  2. `Gender`
  3. `Age`
  4. `Occupation`
  5. `Sleep Duration`
  6. `Quality of Sleep`
  7. `Physical Activity Level`
  8. `Stress Level`
  9. `BMI Category`
  10. `Blood Pressure`
- **Bekannte Fehlerursache beim früheren Versuch:** In Kaggle wird oben geschrieben 400 Zeilen und 13 Spalten, aber es sind nur 10 Spalten in der csv-Datei.

## 2. Git-Konfiguration
- `.gitignore` so konfiguriert, dass csv-Datei nicht angezeigt wird.
- Git-Index von zuvor getrackten Rohdaten bereinigt.
- `docker-compose.yml` nach der Volume-Erweiterung (damit nicht jedes mal Server neu verbinden in pgadmin) committet:
  ```bash
  cd ~/git/sqlmesh
  git add docker-compose.yml
  git commit -m "chore: persist pgadmin data with named volume"

## 3. pgAdmin-Verbindung einrichten
- Über `http://localhost:5050` in pgAdmin eingeloggt und den Server `sqlmesh-postgres` registriert (`Host: postgres`, `Port: 5432`, `Maintenance database: sqlmesh_db`, `Username: postgres`, `Password: password`).
- Nach dem Verbindungsaufbau war der Server aktiv und die Datenbank `sqlmesh_db` sichtbar.

## 4. Schema `raw` & Tabelle anlegen
- Weil PostgreSQL vor einem CSV-Import eine Zieltabelle mit festen Typen erwartet, wurde im Container `sqlmesh-postgres` (Datenbank `sqlmesh_db`) das Schema `raw` angelegt, eine eventuell vorhandene Tabelle verworfen und `raw.sleep_health_lifestyle` mit exakt den 10 Spalten neu erstellt:
  ```bash
  docker exec -i sqlmesh-postgres psql -U postgres -d sqlmesh_db <<'EOF'
  CREATE SCHEMA IF NOT EXISTS raw;
  DROP TABLE IF EXISTS raw.sleep_health_lifestyle;
  CREATE TABLE raw.sleep_health_lifestyle (
    person_id INT,
    gender TEXT,
    age INT,
    occupation TEXT,
    sleep_duration NUMERIC(4,2),
    quality_of_sleep INT,
    physical_activity_level INT,
    stress_level INT,
    bmi_category TEXT,
    blood_pressure TEXT
  );
  EOF
  ```

## 5. CSV-Datei hochladen (`\copy`) & prüfen
- Die lokale CSV-Datei wurde über `STDIN` mit Header-Erkennung (`HEADER true`) in `raw.sleep_health_lifestyle` gestreamt – Ergebnis: `COPY 374`.
- Anschließend wurde die Zeilenzahl geprüft (`row_count = 374`):
  ```bash
  docker exec -i sqlmesh-postgres psql -U postgres -d sqlmesh_db \
    -c "\copy raw.sleep_health_lifestyle FROM STDIN WITH (FORMAT csv, HEADER true)" \
    < data/raw/Sleep_health_and_lifestyle_dataset.csv

  docker exec -i sqlmesh-postgres psql -U postgres -d sqlmesh_db \
    -c "SELECT COUNT(*) AS row_count FROM raw.sleep_health_lifestyle;"
  ```
- In pgAdmin unter `sqlmesh_db → Schemas → raw → Tables → sleep_health_lifestyle` die 10 Spalten kontrolliert und per `SELECT * FROM "raw".sleep_health_lifestyle LIMIT 100;` eine Stichprobe der Daten gesichtet.
- Hinweis zur Ansicht: `postgres` ist die Systemdatenbank; die übrigen Schemas neben `raw` gehören zu SQLMesh und wurden für den Import nicht verändert.
