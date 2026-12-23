# Kaggle Dataset: International Football Results (`raw.football_results`)

Dokumentation des Imports und der SQLMesh-Pipeline im Repository `sqlmesh` (Stand: 23. Dezember 2026).

## Inhaltsverzeichnis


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
