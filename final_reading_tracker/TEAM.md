# TEAM: Reading Tracker (Final project)

**Mode:** solo (approved by the instructor:  Telegram).

## Owners

| Area | Owner | Reviewer |
|---|---|---|
| `features/catalogue/` (Open Library) | Gulnaz Kassym | (solo) |
| `features/shelf/` (MockAPI CRUD) | Gulnaz Kassym | (solo) |
| `features/stats/` (statistics), the On-your-shelf join, `AuthGate` | Gulnaz Kassym | (solo) |
| `features/auth/`, `features/settings/`, `features/profile/`, `features/about/`, `features/home/` | Gulnaz Kassym | (solo) |
| `core/api`, `core/storage`, `core/widgets` | Gulnaz Kassym | (solo) |
| `test/`, `tool/`, release | Gulnaz Kassym | (solo) |

## Backend

- Catalogue: Open Library, `https://openlibrary.org`
- Collection: MockAPI.io, `https://6b183f33130972d84bdd303a.mockapi.io/api/v1/shelf`

## Workflow

Solo: commits go straight to `main`, one change per commit with a message that names the change (`add offline cache for search`, never `fix` / `wip`).

## Contributions

```
$ git shortlog -sn -- lab_02_reading_tracker
    14	Kassym Gulnaz
```

## Decisions

See README → Decisions.
