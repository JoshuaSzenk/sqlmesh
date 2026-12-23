# Kaggle Dataset: International Football Results (`raw.football_results`)

Dokumentation des Imports und der SQLMesh-Pipeline im Repository `sqlmesh` (Stand: 23. Dezember 2026).

## Inhaltsverzeichnis

* [1. Umsetzung Stufe 1: `football_matches_modern`](#1-umsetzung-stufe-1-football_matches_modern)
* [2. Umsetzung Stufe 2: `football_competitive_matches`](#2-umsetzung-stufe-2-football_competitive_matches)
* [3. Umsetzung Stufe 3: `football_match_outcomes`](#3-umsetzung-stufe-3-football_match_outcomes)
* [4. Umsetzung Stufe 4: `football_team_matches`](#4-umsetzung-stufe-4-football_team_matches)
* [5. Umsetzung Stufe 5: `football_team_summary`](#5-umsetzung-stufe-5-football_team_summary)

---

## Ausgangslage & Dataset
- **Quelle:** Kaggle – *International football results from 1872 to 2026*
- **Lokaler Pfad:** `data/raw/football_results.csv` (über `.gitignore` von Git ausgeschlossen)
- **Zieltabelle in PostgreSQL:** `raw.football_results` (Container: `sqlmesh-postgres`, Datenbank: `sqlmesh_db`)
- **Spaltenanzahl:** **9 Spalten**
- **Spalten im CSV:**
  1. `date` – Datum des Spiels
  2. `home_team` – Heimteam
  3. `away_team` – Auswärtsteam
  4. `home_score` – Tore Heimteam (inkl. Verlängerung, ohne Elfmeterschießen)
  5. `away_score` – Tore Auswärtsteam (inkl. Verlängerung, ohne Elfmeterschießen)
  6. `tournament` – Name des Turniers
  7. `city` – Austragungsort (Stadt)
  8. `country` – Austragungsland
  9. `neutral` – `TRUE`/`FALSE`, ob das Spiel auf neutralem Platz stattfand

## CSV-Datei ablegen & prüfen
Die heruntergeladene `results.csv` wurde als `football_results.csv` unter `~/git/sqlmesh/data/raw/` gespeichert. Vor dem Import wurden die ersten Zeilen im Terminal geprüft:

```bash
cd ~/git/sqlmesh
head -n 5 data/raw/football_results.csv
```

## 5. Pipeline (5 Stufen)

Kann sich noch ändern ist der erste Entwurf

```text
raw.football_results (50.093 Zeilen)
 └─ 1. football_matches_modern (match_date >= 2000-01-01, Scores NOT NULL)
     └─ 2. football_competitive_matches (TRIM, ohne Friendly)
         └─ 3. football_match_outcomes (goal_diff, total_goals, match_outcome)
             └─ 4. football_team_match_rows (UNION ALL Heim- & Auswärtssicht)
                 └─ 5. football_team_wins (GROUP BY team: Siege, Tore, Punkte)
```                 

## 1. Umsetzung Stufe 1: `football_matches_modern`

### Was gemacht wurde und wieso
Für die erste Stufe wurde die Datei `models/kaggle-football-results/football_matches_modern.sql` in VS Code im Ordner `models/kaggle-football-results/` angelegt.

* **Warum als Datei in `models/kaggle-football-results/` und nicht in pgAdmin?** Der `MODEL (...)`-Block am Anfang ist SQLMesh-Syntax und kein reines PostgreSQL. SQLMesh liest alle `.sql`-Dateien aus `models/` ein, baut daraus den Abhängigkeitsgraphen und legt die Objekte in der Datenbank an.
* **Warum `kind FULL`?** SQLMesh berechnet die Stufe vollständig, speichert im Hintergrund eine physische Tabelle und legt im Virtual Layer (`sqlmesh__dev`) eine View darauf an.
* **Warum `match_date >= DATE '2000-01-01'` und `NOT NULL`-Checks?** Schirmt die Pipeline von historischen Sonderfällen ab und stellt sicher, dass nur Spiele mit vorhandenen Toren (`home_score`, `away_score`) in die nächsten Stufen gehen.

### Code: `models/kaggle-football-results/football_matches_modern.sql`

```sql
MODEL (
  name sqlmesh.football_matches_modern,
  kind FULL
);

SELECT
  match_date,
  home_team,
  away_team,
  home_score,
  away_score,
  tournament,
  city,
  country,
  neutral
FROM raw.football_results
WHERE match_date >= DATE '2000-01-01'
  AND home_score IS NOT NULL
  AND away_score IS NOT NULL;
```

## 2. Umsetzung Stufe 2: `football_competitive_matches`

### Was gemacht wurde und wieso
Für die zweite Stufe wurde die Datei `models/kaggle-football-results/football_competitive_matches.sql` im Ordner `models/kaggle-football-results/` angelegt.

* **Warum als eigenes Model auf `sqlmesh.football_matches_modern`?** So bleibt die Bereinigungs- und Filterlogik im DAG sauber getrennt: Stufe 2 baut direkt auf den bereits modernen Partien aus Stufe 1 auf und wiederholt deren Filter nicht.
* **Warum `kind FULL`?** Konsistent zu Stufe 1: SQLMesh erzeugt im Hintergrund eine physische Tabelle und legt im Virtual Layer (`sqlmesh__dev`) eine View darauf an.
* **Warum `TRIM(...)` und `AS`?** `TRIM` entfernt führende und nachfolgende Leerzeichen in den Textspalten (`home_team`, `away_team`, `tournament`, `city`, `country`). Da ein Funktionsaufruf kein reiner Spaltenname mehr ist, sorgt `AS` dafür, dass die Spaltennamen im Ergebnis erhalten bleiben.
* **Warum `WHERE TRIM(tournament) <> '' AND LOWER(TRIM(tournament)) <> 'friendly'`?** Filtert leere Turniernamen sowie Freundschaftsspiele (unabhängig von Groß-/Kleinschreibung) heraus, sodass nur Pflichtspiele übrig bleiben.

### Code: `models/kaggle-football-results/football_competitive_matches.sql`

```sql
MODEL (
  name sqlmesh.football_competitive_matches,
  kind FULL
);

SELECT
  match_date,
  TRIM(home_team) AS home_team,
  TRIM(away_team) AS away_team,
  home_score,
  away_score,
  TRIM(tournament) AS tournament,
  TRIM(city) AS city,
  TRIM(country) AS country,
  neutral
FROM sqlmesh.football_matches_modern
WHERE TRIM(tournament) <> ''
  AND LOWER(TRIM(tournament)) <> 'friendly';
```

## 3. Umsetzung Stufe 3: `football_match_outcomes`

### Was gemacht wurde und wieso
Für die dritte Stufe wurde die Datei `models/kaggle-football-results/football_match_outcomes.sql` angelegt.

* **Warum als eigenes Model auf `sqlmesh.football_competitive_matches`?** So bleibt die Ableitung des Spielausgangs sauber von den Filter- und Bereinigungsschritten (Stufe 1 und 2) getrennt. Die Zeilenanzahl bleibt unverändert bei rund `17.6 k rows`.
* **Warum `kind FULL`?** Konsistent zu den vorherigen Stufen: SQLMesh speichert eine physische Tabelle im Hintergrund und aktualisiert die View im Virtual Layer (`sqlmesh__dev`).
* **Warum `CASE WHEN ... THEN ... ELSE ... END AS match_outcome`?** Die Spielausgänge werden direkt anhand von `home_score` und `away_score` in drei eindeutige Kategorien (`HOME_WIN`, `AWAY_WIN`, `DRAW`) übersetzt. Das macht die spätere Auswertung pro Team (Stufe 4 und 5) deutlich lesbarer und fehlerärmer.

### Code: `models/kaggle-football-results/football_match_outcomes.sql`

```sql
MODEL (
  name sqlmesh.football_match_outcomes,
  kind FULL
);

SELECT
  match_date,
  home_team,
  away_team,
  home_score,
  away_score,
  tournament,
  city,
  country,
  neutral,
  CASE
    WHEN home_score > away_score THEN 'HOME_WIN'
    WHEN away_score > home_score THEN 'AWAY_WIN'
    ELSE 'DRAW'
  END AS match_outcome
FROM sqlmesh.football_competitive_matches;
```

## 4. Umsetzung Stufe 4: `football_team_matches`

### Was gemacht wurde und wieso
Für die vierte Stufe wurde die Datei `models/kaggle-football-results/football_team_matches.sql` angelegt.

* **Warum `UNION ALL`?** Ein Spiel hat immer zwei beteiligte Teams (`home_team` und `away_team`). Mit `UNION ALL` wird jede Partie aus `sqlmesh.football_match_outcomes` in zwei Zeilen aufgelöst – einmal aus Sicht des Heimteams (`is_home = TRUE`) und einmal aus Sicht des Auswärtsteams (`is_home = FALSE`). Die Zeilenanzahl verdoppelt sich dadurch exakt von `17.6 k` auf `35.2 k rows`.
* **Warum `UNION ALL` statt `UNION`?** `UNION` würde nach Duplikaten suchen und die Abfrage unnötig verlangsamen. Da die beiden Abfragen durch `is_home` (`TRUE` vs. `FALSE`) ohnehin eindeutig voneinander getrennt sind, ist `UNION ALL` schneller und sauberer.
* **Warum `goals_for`, `goals_against` und `result`?** Die Tore und Spielausgänge (`HOME_WIN`, `AWAY_WIN`, `DRAW`) werden jeweils aus Perspektive des betrachteten Teams (`team`) normalisiert zu `WIN`, `LOSS` oder `DRAW`. So lässt sich in Stufe 5 ohne komplexe `CASE`-Unterscheidungen direkt nach `team` aggregieren.
* **Warum `kind FULL`?** Konsistent zu den vorherigen Stufen: SQLMesh speichert eine physische Tabelle im Hintergrund und aktualisiert die View im Virtual Layer (`sqlmesh__dev`).

### Code: `models/kaggle-football-results/football_team_matches.sql`

```sql
MODEL (
  name sqlmesh.football_team_matches,
  kind FULL
);

SELECT
  match_date,
  tournament,
  city,
  country,
  neutral,
  home_team AS team,
  away_team AS opponent,
  TRUE AS is_home,
  home_score AS goals_for,
  away_score AS goals_against,
  CASE
    WHEN match_outcome = 'HOME_WIN' THEN 'WIN'
    WHEN match_outcome = 'AWAY_WIN' THEN 'LOSS'
    ELSE 'DRAW'
  END AS result
FROM sqlmesh.football_match_outcomes

UNION ALL

SELECT
  match_date,
  tournament,
  city,
  country,
  neutral,
  away_team AS team,
  home_team AS opponent,
  FALSE AS is_home,
  away_score AS goals_for,
  home_score AS goals_against,
  CASE
    WHEN match_outcome = 'AWAY_WIN' THEN 'WIN'
    WHEN match_outcome = 'HOME_WIN' THEN 'LOSS'
    ELSE 'DRAW'
  END AS result
FROM sqlmesh.football_match_outcomes;
```

## 5. Umsetzung Stufe 5: `football_team_summary`

### Was gemacht wurde und wieso
Für die fünfte und letzte Stufe wurde die Datei `models/kaggle-football-results/football_team_summary.sql` angelegt.

* **Warum als eigenes Model auf `sqlmesh.football_team_matches`?** Dank der Team-Normalisierung aus Stufe 4 steht jedes Team einheitlich in der Spalte `team`. Die Aggregation pro Team lässt sich dadurch sauber mit `GROUP BY team` berechnen und liefert eine kompakte Übersichtstabelle (`303 rows`).
* **Warum `COUNT(*) FILTER (WHERE ...)`?** PostgreSQL unterstützt die `FILTER`-Klausel direkt bei Aggregatfunktionen. Dadurch lassen sich Siege (`WIN`), Unentschieden (`DRAW`) und Niederlagen (`LOSS`) deutlich kürzer und lesbarer zählen als mit verschachtelten `SUM(CASE WHEN ... END)`-Konstrukten.
* **Warum keine Punkte?** Da es sich um eine reine Gesamtstatistik über verschiedene Turniere und Zeiträume handelt, wird bewusst auf eine Punktewertung verzichtet. Stattdessen werden nur die absoluten Kennzahlen (`matches_played`, `wins`, `draws`, `losses`, `goals_for`, `goals_against`) ausgegeben und nach Anzahl der Spiele und Siege sortiert.
* **Warum `kind FULL`?** Konsistent zu den vorherigen Stufen: SQLMesh speichert eine physische Tabelle im Hintergrund und aktualisiert die View im Virtual Layer (`sqlmesh__dev`).

### Code: `models/kaggle-football-results/football_team_summary.sql`

```sql
MODEL (
  name sqlmesh.football_team_summary,
  kind FULL
);

SELECT
  team,
  COUNT(*) AS matches_played,
  COUNT(*) FILTER (WHERE result = 'WIN') AS wins,
  COUNT(*) FILTER (WHERE result = 'DRAW') AS draws,
  COUNT(*) FILTER (WHERE result = 'LOSS') AS losses,
  SUM(goals_for) AS goals_for,
  SUM(goals_against) AS goals_against
FROM sqlmesh.football_team_matches
GROUP BY team
ORDER BY matches_played DESC, wins DESC, team ASC;
```