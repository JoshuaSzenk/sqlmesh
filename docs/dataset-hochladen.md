# Dataset hochladen & Docker-Compose-Setup (PostgreSQL 18 + pgAdmin 4)

Dokumentation aller bisherigen Schritte im Repository `sqlmesh` (Stand: 22. Dezember 2026).

## 1. Ausgangslage & Datenset
- **Rohdaten-Datei:** `data/raw/Sleep_health_and_lifestyle_dataset.csv`
- **Spaltenanzahl:** **10 Spalten** (nicht 12 oder 13 wie teils in Originalbeschreibungen erwähnt)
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
- **Bekannte Fehlerursache beim früheren Versuch:** Ein `CREATE TABLE` mit 13 Spalten passte nicht zur Datei und brach beim Import (u. a. bei `heart_rate`) ab.

## 2. Git-Konfiguration
- `.gitignore` so konfiguriert, dass `data/raw/` und `*.csv` ignoriert werden.
- Git-Index von zuvor getrackten Rohdaten bereinigt.
- `docker-compose.yml` nach der Volume-Erweiterung committet:
  ```bash
  cd ~/git/sqlmesh
  git add docker-compose.yml
  git commit -m "chore: persist pgadmin data with named volume"
