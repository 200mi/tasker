# Ideas

Atomic IDEAs for `tasker`. Per `RULE_ideas-location-status`:

- Backlog / parked / discarded ideas live here as `IDEA-NNN-<slug>.md`.
- In-progress and complete ideas move to `docs/archive/YYYY-MM-idea-NNN-<slug>/` (kept there permanently — neither completion nor rejection renames the dir).

## 🚧 In Progress

_(none)_

## 💡 Backlog

_(none yet — capture new ideas with `/idea`)_

## ✅ References — Implemented

### IDEA-001: Django + Docker Compose Skeleton ✅ COMPLETE

**Status**: ✅ **COMPLETE** · **Completed**: 2026-05-19 · **See**: [Archive](../archive/2026-05-idea-001-django-docker-compose-skeleton/IDEA-001.md), [Plan](../archive/2026-05-idea-001-django-docker-compose-skeleton/2026-05-19-django-docker-compose-skeleton-plan.md).

Shipped the minimum runnable surface: Django 5.2.9 behind Daphne (single ASGI, HTTP + WS), Postgres 16, Redis 7, nginx (alpine) reverse proxy on host port 80. apps/ dotted-package layout with `apps.users` (custom User, UUID pk), `apps.common` (BaseModel abstract), and registered-but-empty `apps.projects` / `apps.tasks` for future IDEAs. Settings split base/dev/prod with python-dotenv; Channels 4 + DRF wired but no consumers / viewsets yet. Makefile shortcuts (`up`, `down`, `shell`, `test`, `migrate`, `self-sweep`, `psql`, `redis-cli`); pytest-django wired with a placeholder smoke test. Full plan verification (5 checks) green end-to-end. First complete mind-vault loop on this project — `/idea` → `/plan` → `/work` → `/wrap`.
