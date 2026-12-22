# Beispielaufgabe: Mehrstufige SQLMesh-Pipeline

## Ausgangslage
Wie in `dataset-hochgeladen.md` dokumentiert, wurde das Dataset `raw.sleep_health_lifestyle` (374 Zeilen, 10 Spalten) über PostgreSQL 18 (`sqlmesh-postgres`, Port `5435`) in die Datenbank geladen und per pgAdmin 4 (Port `5050`) gegengeprüft. Die Anbindung von SQLMesh (inklusive `postgres`-Dialekt und strikten Linter-Regeln) ist in `config.yaml` hinterlegt, während die Infrastruktur über `docker-compose.yml` mit persistenten Named Volumes läuft.

## Ziel der Aufgabe
Anstelle eines einzelnen `SELECT`-Statements soll eine mehrstufige Transformations-Pipeline (DAG) in SQLMesh aufgebaut werden, bei der jeder Filter- bzw. Auswertungsschritt ein eigenes Model bildet und auf dem Ergebnis der vorherigen Stufe aufbaut.

## Geplante Pipeline (4 Stufen)

```text
raw.sleep_health_lifestyle (374 Zeilen)
  └── 1. Alter > 30 (Staging / Basis-Filter)
        └── 2. BMI Category nicht Normal / Normal Weight
              └── 3. Quality of Sleep <= 4
                    └── 4. Occupation auswerten (Anzahl verbleibender Berufe)
