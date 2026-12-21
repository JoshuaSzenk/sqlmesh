# Get Started

Dokumentation meines SQLMesh-Durchlaufs ab dem Get-Started-Einstieg im Projekt `~/git/sqlmesh`.

## Inhaltsverzeichnis

* [1. Quick Start](#1-quick-start)
* [2. Perequisities](#2-prerequisites)
* [3. Installation](#3-installation)
* [4. CLI](#4-cli)

---

## 1. Quick Start

Die Quickstart-Seite selbst ist nur der Einstieg und verweist auf Prerequisites, CLI Quickstart und das Übersichtsvideo. Offiziell läuft das Beispielprojekt lokal auf DuckDB ohne eigene Konfiguration; ich habe das Ganze aber **nicht** auf DuckDB gemacht, sondern selbst direkt auf **PostgreSQL** (in meinem bestehenden Projektverzeichnis `~/git/sqlmesh`), um den Grundworkflow aus Modell anpassen, in `dev` testen und backfillen, prüfen, auf `prod` ausrollen und gegenprüfen einmal komplett durchzuspielen.

## 2. Prerequisites

In der SQLMesh-Doku wird als Mindestvoraussetzung Python 3.8+ genannt und per `python3 --version` bzw. `python --version` geprüft. Bei mir lief das Ganze auf macOS mit **Python 3.12** im lokalen `.venv` sowie einem laufenden **PostgreSQL 18** im Container `sqlmesh-postgres` (Port `5435`, Datenbank `sqlmesh_db`).

```bash
python3 --version
```

## 3. Installation

In der Doku wird ein lokales Virtual Environment (`python -m venv .venv` + `source .venv/bin/activate`), die Core-Installation (`pip install sqlmesh`) sowie das Nachinstallieren von Extras (z. B. für GitHub oder SQL-Engines wie Postgres) beschrieben – danach geht es wahlweise über CLI, Notebook oder Browser UI weiter.

In meinem Repo `~/git/sqlmesh` habe ich `.venv` mit Python 3.12 angelegt/aktiviert, SQLMesh mit dem Postgres-Extra installiert (da ich gegen PostgreSQL 18 im Container `sqlmesh-postgres` auf Port `5435` arbeite) und mich für den CLI-Weg entschieden:

```bash
cd ~/git/sqlmesh
python -m venv .venv
source .venv/bin/activate
pip install "sqlmesh[postgres]"
```

## 4. CLI

In der offiziellen CLI-Anleitung wird das Beispielprojekt über `sqlmesh init` mit DuckDB erzeugt und anschließend durch die Schritte 1 bis 6 geführt. Da ich im bestehenden Repository `~/git/sqlmesh` gegen **PostgreSQL 18** im Container `sqlmesh-postgres` (Port `5435`, Datenbank `sqlmesh_db`) arbeite, habe ich die Schritte direkt auf mein Setup übertragen.

### Projekt anlegen & initialisieren (`sqlmesh init`)
Laut Doku erstellt man ein Verzeichnis, aktiviert das `.venv` und startet den Scaffold-Generator mit `sqlmesh init` (dort im Tutorial: `DEFAULT` [1], `DuckDB` [1], CLI-Modus `DEFAULT` [1]; bei Postgres wählt man entsprechend die Postgres-Engine bzw. pflegt die Zugangsdaten in `config.yaml`).

```bash
mkdir sqlmesh-example
cd sqlmesh-example
source .venv/bin/activate
sqlmesh init
```

### `prod`-Umgebung initialisieren (`sqlmesh plan`)
Der erste `sqlmesh plan` führt die Tests aus (im Tutorial gegen DuckDB, z. B. `test_full_model.yaml`), erkennt die neuen Modelle (`full_model`, `incremental_model`, `seed_model`), zeigt den Backfill-Zeitraum für `incremental_model` (ab `2020-01-01`) und legt nach `y` sowohl die physischen Tabellen als auch die Virtual-Layer-Views im `prod`-Schema an.

```bash
sqlmesh plan
```

### Modell anpassen (`models/incremental_model.sql`)
Ich habe `models/incremental_model.sql` direkt unter `item_id` um die Spalte `'z' AS new_column,` (inklusive Komma) erweitert und gespeichert.

```sql
SELECT
  id,
  item_id,
  'z' AS new_column, -- Added column
  event_date
FROM sqlmesh_example.seed_model
WHERE
  event_date between @start_date and @end_date
```

### Dev-Umgebung anlegen & backfillen (`sqlmesh plan dev`)
Mit `sqlmesh plan dev` habe ich aus `prod` heraus eine isolierte `dev`-Umgebung erzeugt:
- SQLMesh hat die Tests ausgeführt und den Diff angezeigt (`sqlmesh_example__dev.incremental_model` direkt geändert, `sqlmesh_example__dev.full_model` indirekt betroffen)
- Die Änderung wurde als *Non-breaking* eingestuft, sodass `full_model` nicht neu gebackfillt werden musste
- Nach Bestätigung mit `y` lief der Backfill in den `dev`-Stand, während `prod` zunächst unverändert blieb

```bash
sqlmesh plan dev
```

### Änderungen in `dev` validieren & Gegenprobe in `prod` (`sqlmesh fetchdf`)
Zur Kontrolle habe ich die Daten aus `dev` abgefragt (dort war `new_column` mit `z` vorhanden) und mit `prod` verglichen, bevor der Rollout lief.

```bash
sqlmesh fetchdf "SELECT id, item_id, new_column, event_date FROM sqlmesh_example__dev.incremental_model LIMIT 7"
sqlmesh fetchdf "SELECT id, item_id, event_date FROM sqlmesh_example.incremental_model LIMIT 7"
```

### Rollout nach `prod` & Validierung (`sqlmesh plan` + `fetchdf`)
Nach dem Testen in `dev` habe ich die Änderung über `sqlmesh plan` (bzw. `sqlmesh plan prod`) nach `prod` übernommen. Da die Berechnung bereits in `dev` gelaufen war, übersprang SQLMesh physische Updates und Batches (`SKIP`) und führte nur ein Virtual Update der Views aus. Danach habe ich das Ergebnis erneut geprüft.

```bash
sqlmesh plan
sqlmesh fetchdf "SELECT id, item_id, new_column, event_date FROM sqlmesh_example.incremental_model LIMIT 7"
```

### Gegenprobe direkt in PostgreSQL (pgAdmin / `psql`)
Zusätzlich zu `sqlmesh fetchdf` habe ich direkt in **PostgreSQL 18** (`sqlmesh-postgres`, Port `5435`, Datenbank `sqlmesh_db`) geprüft – wahlweise per Sichtkontrolle in **pgAdmin** oder per `psql` –, ob `new_column` in `sqlmesh_example.incremental_model` ankommt.

```bash
docker exec -it sqlmesh-postgres psql -U postgres -d sqlmesh_db -c "SELECT id, item_id, new_column, event_date FROM sqlmesh_example.incremental_model LIMIT 5;"
```
