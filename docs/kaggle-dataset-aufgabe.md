# Beispielaufgabe: Mehrstufige SQLMesh-Pipeline

## Inhaltsverzeichnis

* [1. Umsetzung Stufe 1: `sqlmesh_age_over_29`](#1-umsetzung-stufe-1-sqlmesh_age_over_29)
* [2. Umsetzung Stufe 2: `filter_non_normal_bmi`](#2-umsetzung-stufe-2-filter_non_normal_bmi)
* [3. Umsetzung Stufe 3 (Anpassung): `sqlmesh_filter_good_sleep_quality`](#3-umsetzung-stufe-3-anpassung-sqlmesh_filter_good_sleep_quality)
* [4. Umsetzung Stufe 4: `sqlmesh_occupation_counts`](#4-umsetzung-stufe-4-sqlmesh_occupation_counts)

---

## Ausgangslage
Wie in `dataset-hochgeladen.md` dokumentiert, wurde das Dataset `raw.sleep_health_lifestyle` (374 Zeilen, 10 Spalten) über PostgreSQL 18 (`sqlmesh-postgres`, Port `5435`) in die Datenbank geladen und per pgAdmin 4 (Port `5050`) gegengeprüft. Die Anbindung von SQLMesh (inklusive `postgres`-Dialekt und strikten Linter-Regeln) ist in `config.yaml` hinterlegt, während die Infrastruktur über `docker-compose.yml` mit persistenten Named Volumes läuft.

## Ziel der Aufgabe
Anstelle eines einzelnen `SELECT`-Statements soll ein mehrstufiges Modell in SQLMesh aufgebaut werden, bei der jeder Filter- bzw. Auswertungsschritt ein eigenes Model bildet und auf dem Ergebnis der vorherigen Stufe aufbaut.

## Pipeline (4 Stufen)

```text
raw.sleep_health_lifestyle (374 Zeilen)
  └── 1. Alter > 29 / ab 30 Jahren (sqlmesh_age_over_29)
        └── 2. BMI Category nicht Normal / Normal Weight (filter_non_normal_bmi)
              └── 3. Quality of Sleep >= 6 (filter_good_sleep_quality)
                    └── 4. Occupation auswerten (occupation_counts)
```

## 1. Umsetzung Stufe 1: `sqlmesh_age_over_29`

### Was gemacht wurde und wieso
Statt ein SQL-Statement direkt in pgAdmin auszuführen, wurde für die erste Stufe eine eigene Datei `models/kaggle-sleep-health-and-lifestyle/sqlmesh_age_over_29.sql` im SQLMesh-Projektordner angelegt.

* **Warum als Datei in `models/kaggle-sleep-health-and-lifestyle/` und nicht in pgAdmin?** Der `MODEL (...)`-Block am Anfang ist SQLMesh-Syntax und kein reines PostgreSQL. SQLMesh liest alle `.sql`-Dateien aus `models/` ein, baut daraus den Abhängigkeitsgraphen und erstellt die zugehörigen Tabellen bzw. Views automatisch in der Datenbank.
* **Warum `kind FULL`?** Damit berechnet SQLMesh das Ergebnis vollständig, speichert es als physische Tabelle im Hintergrund und legt im Entwicklungsschema `sqlmesh__dev` eine View (Sicht) darauf an. So ist die Verarbeitung einfach, reproduzierbar und stabil.
* **Warum `WHERE age > 29`?** Bei ganzzahligen Alterswerten entspricht `> 29` exakt „ab 30 Jahren“ (inklusive 30).

### Code: `models/kaggle-sleep-health-and-lifestyle/sqlmesh_age_over_29.sql`

```sql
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
```

### Ausführen & Stolpersteine
1. **Virtuelle Umgebung aktivieren:** Im Terminal kam zunächst `zsh: command not found: sqlmesh`, weil SQLMesh lokal in `.venv` installiert ist. Vor dem Ausführen muss die Umgebung aktiviert werden:
   ```bash
   source .venv/bin/activate
   ```
2. **Model planen und ausführen:**
   ```bash
   sqlmesh plan dev
   ```

### Ergebnis in pgAdmin 4 prüfen
Da SQLMesh im Virtual Layer Views verwendet, liegt das Ergebnis nicht unter *Tabellen*, sondern unter **`sqlmesh_db` → `Schemas` → `sqlmesh__dev` → `Sichten` → `sqlmesh_age_over_29`**. Alternativ kann es im Query Tool abgefragt werden:

```sql
SELECT * FROM sqlmesh__dev.sqlmesh_age_over_29;
```

## 2. Umsetzung Stufe 2: `filter_non_normal_bmi`

### Was gemacht wurde und wieso
Für die zweite Stufe wurde die Datei `models/kaggle-sleep-health-and-lifestyle/filter_non_normal_bmi.sql` im Ordner `models/kaggle-sleep-health-and-lifestyle/` angelegt.

* **Warum als eigenes Model auf `sqlmesh.sqlmesh_age_over_29`?** So bleibt die Filterlogik im Pipeline-Ablauf (Abhängigkeitsgraph/DAG) sauber getrennt und nachvollziehbar: Stufe 2 arbeitet nur auf den bereits altersgefilterten 355 Zeilen und muss den Altersfilter nicht wiederholen.
* **Warum `kind FULL`?** Konsistent zu Stufe 1: SQLMesh erzeugt im Hintergrund eine physische Tabelle und legt im Virtual Layer (`sqlmesh__dev`) eine View darauf an.
* **Warum `LOWER(TRIM(bmi_category)) NOT IN ('normal', 'normal weight')`?** Schließt beide erwarteten Normalgewichts-Labels aus und fängt zugleich abweichende Groß-/Kleinschreibung oder versehentliche Leerzeichen ab.

### Code: `models/kaggle-sleep-health-and-lifestyle/filter_non_normal_bmi.sql`

```sql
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
```

### Ausführen
```bash
sqlmesh plan dev
```

Nach dem Backfill (`y`) ist die Sicht unter `sqlmesh_db` → `Schemas` → `sqlmesh__dev` → `Sichten` → `flt_non_normal_bmi` einsehbar.

## 3. Umsetzung Stufe 3 (Anpassung): `sqlmesh_filter_good_sleep_quality`

### Was gemacht wurde und wieso
* **Filter-Schwellenwert angepasst:** In `models/kaggle-sleep-health-and-lifestyle/sqlmesh_filter_good_sleep_quality.sql` wurde die Bedingung von `quality_of_sleep <= 4` auf `quality_of_sleep >= 6` geändert.
* **Grund für die Änderung:** Nach den vorgelagerten Stufen (`sqlmesh_age_over_29` und `filter_non_normal_bmi`, 153 Zeilen) blieben bei `<= 4` nur noch 2 Datensätze übrig. Durch `>= 6` steigt die Treffermenge auf **148 Zeilen**, sodass die nachfolgende Aggregation in Stufe 4 (`mart_occupation_counts`) eine belastbare Verteilung über mehrere Berufe liefert.
* **SQLMesh-Verhalten (`sqlmesh plan dev`):** Die Änderung wurde als `Directly Modified (Breaking)` erkannt, per Full Refresh (`1/1`) neu gebackfillt und der Virtual Layer (`5/5`) aktualisiert.

### Code: `models/kaggle-sleep-health-and-lifestyle/sqlmesh_filter_good_sleep_quality.sql`

```sql
MODEL (
  name sqlmesh.filter_good_sleep_quality,
  kind FULL
);

SELECT
  person_id,
  gender,
  age,.sql 
  occupation,
  sleep_duration,
  quality_of_sleep,
  physical_activity_level,
  stress_level,
  bmi_category,
  blood_pressure
FROM sqlmesh.filter_non_normal_bmi
WHERE quality_of_sleep >= 6;
```

### Ausführen & Prüfen
```bash
sqlmesh plan dev
```

## 4. Umsetzung Stufe 4: `sqlmesh_occupation_counts`

### Was gemacht wurde und wieso
* **Aufbau auf Stufe 3:** Das Model aggregiert die 148 Datensätze aus `sqlmesh.filter_good_sleep_quality` auf Berufsebene (`occupation`, `anzahl`).
* **CTE statt `WHERE`:** `counts_by_occupation` kapselt `COUNT(*)` und `GROUP BY occupation`, die äußere Abfrage sortiert absteigend nach Anzahl und danach nach Beruf.
* **Ergebnis:** Nach `sqlmesh plan dev` (`y`) steht die Sicht unter `sqlmesh__dev.occupation_counts` im Virtual Layer bereit.

### Code: `models/kaggle-sleep-health-and-lifestyle/sqlmesh_occupation_counts.sql`

```sql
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
```
 