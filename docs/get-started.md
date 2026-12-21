# Get Started

Dokumentation meines SQLMesh-Durchlaufs ab dem Get-Started-Einstieg im Projekt `~/git/sqlmesh`.

## Inhaltsverzeichnis

* [1. Quick Start](#1-quick-start)
* [2. Perequisities](#2-prerequisites)
* [3. Installation](#3-installation)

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
