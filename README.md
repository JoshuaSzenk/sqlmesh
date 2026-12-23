# SQLMesh Workspace

Lokales SQLMesh-Projekt für den Einstieg in modellbasierte Transformationen, `dev`/`prod`-Umgebungen und Datenvalidierung.

Referenz: [SQLMesh Documentation](https://sqlmesh.readthedocs.io/en/stable/)

## Projektstruktur

```text
sqlmesh/
├── docs/
│   ├── dataset-hochladen.md
│   ├── get-started.md
│   ├── kaggle-dataset-aufgabe.md
│   └── kaggle-football-results-dataset.md
├── models/
│   ├── kaggle-football-results/
│   │   ├── football_competitive_matches.sql
│   │   ├── football_match_outcomes.sql
│   │   ├── football_matches_modern.sql
│   │   ├── football_team_matches.sql
│   │   ├── football_team_summary.sql
│   └── kaggle-sleep-health-and-lifestyle/
│       ├── sqlmesh_age_over_29.sql
│       ├── sqlmesh_filter_good_sleep_quality.sql
│       ├── sqlmesh_filter_non_normal_bmi.sql
│       └── sqlmesh_occupation_counts.sql
├── audits/
├── logs/
├── macros/
├── seeds/
├── tests/
├── .gitignore
├── config.yaml
├── docker-compose.yml
└── README.md

## Dokumentation

- Weiter zur Schritt-für-Schritt-Übersicht in [get-started.md](./get-started.md).
- Weiter zu Schritt-für-Schritt-Übersicht in [dataset-hochladen.md](./dataset-hochladen.md).
- Weiter zu Schritt-für-Schritt-Übersicht in [kaggle-dataset-aufgabe.md](./kaggle-dataset-aufgabe.md).
- Weiter zu Schritt-für-Schritt-Übersicht in [kkaggle-football-results-dataset.md](./kaggle-football-results-dataset.md).
