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
