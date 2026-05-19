# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

`tasker` — a simple project/task manager built with Django, deployable via Docker Compose.

The primary purpose of this repo is to serve as a **testbed for the mind-vault workflows** (`/idea`, `/plan`, `/work`, `/wrap`, `/compound`, `/sprint-auto`, review-loops). Feature scope is intentionally modest so the workflow plumbing — not the domain — is what gets exercised.

## Status

Bootstrapped via IDEA-001 (2026-05-19). The minimum runnable surface is live: Django 5.2.9 behind Daphne, Postgres 16, Redis 7, nginx alpine. No domain models yet — `apps.projects` and `apps.tasks` are registered-but-empty AppConfigs waiting for IDEA-002+.

## Stack (intended)

- Python via pyenv (no global pip)
- Django 5.2.9 + DRF
- Django Channels + Daphne
- PostgreSQL
- Redis (cache + Channels layer; Celery broker if/when added)
- Docker Compose for everything — no bare `docker` commands, no host-level installs
- Makefile-first; raw commands only when no target exists

## Mind-vault conventions

- Atomic IDEAs live in `docs/ideas/IDEA-NNN-<slug>.md`; index at `docs/ideas/README.md`.
- Per-IDEA archive at `docs/archive/YYYY-MM-idea-NNN-<slug>/` (plan, devlog, amendments).
- Sprint workflow: `/idea` → `/plan` → `/work` → review-loop → `/wrap` → `/compound`.
- Feature work on worktree-isolated branches; PRs target `main`; human merges (see `RULE_git-safety`).
- Self-sweep (pyflakes on touched `.py`) before every push (see `RULE_self-sweep-before-push`).

## Commands

All make targets execute inside the `web` container — never run `python` / `pip` / `pytest` directly on the host.

```
make up / make down         # bring stack up / down
make ps / make logs         # status + tail
make shell                  # bash inside web
make migrate                # apply migrations
make makemigrations ARGS=<app>
make createsuperuser
make test ARGS="-x apps/common"     # pytest; ARGS is forwarded
make self-sweep PATHS="apps tasker" # pyflakes per RULE_self-sweep-before-push
make psql / make redis-cli  # open clients against the stack's data services
```

Run a single test (per `surgical-tdd`): `make test ARGS="apps/common/tests/test_smoke.py::test_addition"`.

## What lives where

- `compose.yml`, `Dockerfile`, `docker/nginx/default.conf` — container definitions
- `Makefile` — developer shortcuts
- `requirements/{base,dev}.txt` — pinned deps; dev pulls base via `-r`
- `tasker/` — Django project package (`settings/{base,dev,prod}.py`, `urls`, `asgi`, `routing`, `views`)
- `apps/` — domain apps registered as `apps.<name>`; `apps.common` (BaseModel), `apps.users` (custom User UUID pk), `apps.projects` + `apps.tasks` (stubs for future IDEAs)
- `docs/ideas/`, `docs/archive/` — mind-vault artefacts
- `.env.template` — env var contract; real `.env` is gitignored and off-limits to Claude

Settings split is non-obvious: `dev.py` / `prod.py` use an explicit `from . import base` + attribute-copy loop instead of `from .base import *` — pyflakes-clean equivalent of the canonical Django wildcard, so `make self-sweep` stays noise-free.

The IDEA-001 archive ([`docs/archive/2026-05-idea-001-django-docker-compose-skeleton/`](docs/archive/2026-05-idea-001-django-docker-compose-skeleton/)) is the canonical reference for the bootstrap's design decisions.
