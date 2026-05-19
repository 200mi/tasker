---
stage: plan
slug: django-docker-compose-skeleton
created: 2026-05-19
source: ./IDEA-001.md
status: shipped
project: tasker
---

# Plan — IDEA-001: Django + Docker Compose Skeleton

## Context

`tasker` is a greenfield repo whose primary purpose is to serve as a testbed for the mind-vault sprint workflow. The seed commit on `feature/bootstrap` landed `CLAUDE.md`, `.gitignore`, and a directory skeleton (`apps/`, `tasker/`, `docs/ideas/`, `docs/archive/`) — enough for `/idea` to capture IDEA-001 but not enough for anything to actually run.

This plan turns the seed into a runnable stack: Django 5.2.9 behind Daphne (single ASGI for HTTP + WebSocket), Postgres 16, Redis 7, with nginx in front as a reverse proxy. Once shipped, every subsequent IDEA — auth, project model, task model, HTMX UI — has a working surface to bite on, and the IDEA-001 loop itself (`/idea` → `/plan` → `/work` → `/wrap` → `/compound`) becomes the first dogfooded complete cycle.

## Problem Frame

Today the repo has structure (empty `__init__.py` files in `apps/`, an empty `tasker/settings/`) but no executable code. `docker compose up` can't run because there is no `compose.yml`. `make` doesn't exist. `manage.py` doesn't exist. Future IDEAs can't be planned against concrete files because no concrete files exist yet, and `/work` has nothing to verify against. The block is total — nothing past `/idea` is unblocked until this lands.

## Requirements Trace

- **R1.** `docker compose up -d` (via `make up`) brings up 4 healthy containers — `web` (Daphne), `db` (Postgres 16), `redis` (Redis 7), `nginx` (alpine) — with proper `depends_on` health gating. *(IDEA Proposal §1)*
- **R2.** A request to `http://localhost/` (nginx on host port 80 by default; configurable via `NGINX_HOST_PORT`) returns 200 from a Django view served via nginx → Daphne. *(IDEA Proposal smoke test)*
- **R3.** Daphne is the single ASGI server (HTTP + WebSocket); no Gunicorn/WSGI path. *(CLAUDE.md Stack §3)*
- **R4.** nginx `proxy_pass` config carries WebSocket upgrade headers so future Channels consumers work without nginx changes. *(IDEA, CLAUDE.md "nginx with `proxy_pass` in front")*
- **R5.** Django settings split into `tasker/settings/{base,dev,prod}.py`; env-driven via `.env` (and `.env.template` for the contract). *(IDEA Proposal §6)*
- **R6.** `apps/` directory hosts app packages registered as `apps.<name>` (e.g. `apps.users`). For this IDEA, only `apps.common` (`BaseModel`) and `apps.users` (custom `User` overriding `id` to UUID) ship with real content; `apps.projects` and `apps.tasks` stay as empty registered packages awaiting their own IDEAs. *(IDEA Proposal §2, CLAUDE.md "apps/ — domain apps")*
- **R7.** Makefile exposes: `up`, `down`, `build`, `rebuild`, `logs`, `ps`, `shell`, `test`, `migrate`, `makemigrations`, `createsuperuser`, `self-sweep`, `psql`, `redis-cli`. *(IDEA Proposal §4, RULE_self-sweep-before-push)*
- **R8.** `requirements/base.txt` + `requirements/dev.txt`; dev pulls base via `-r base.txt` and adds `pytest`, `pytest-django`, `pyflakes`, `ipython`. *(IDEA Proposal §7)*
- **R9.** `pytest.ini` configured so `make test` works without per-invocation flags; pytest discovers tests under `apps/` and `tasker/`. *(IDEA Proposal §8)*
- **R10.** `.gitignore` (already shipped) excludes real `.env` files; `.env.template` is the tracked contract. `.dockerignore` keeps build context lean. *(IDEA Proposal §6)*
- **R11.** A `VERSION` file at repo root holds a single-line semver string (seed: `0.0.1`) so `/wrap` can surface version-bump considerations. *(mind-vault `wrap` skill)*
- **R12.** `docs/ideas/README.md` and `docs/devlog.md` exist so subsequent `/idea` and `/wrap` invocations have their target index/log present. *(IDEA Proposal §9, CLAUDE.md Mind-vault conventions)*

## Scope Boundaries

**In scope:**

- `compose.yml`, `Dockerfile`, `.dockerignore`
- `docker/nginx/default.conf`
- `Makefile`
- `requirements/{base,dev}.txt`
- `pytest.ini`
- `.env.template`
- `VERSION`
- `manage.py`
- `tasker/{__init__,asgi,urls,routing,views}.py`
- `tasker/settings/{__init__,base,dev,prod}.py`
- `apps/common/{apps,models}.py` (BaseModel — UUID pk + timestamps)
- `apps/users/{apps,models,admin}.py` (custom `User` with UUID pk)
- `apps/projects/apps.py`, `apps/tasks/apps.py` (registered AppConfig, no models)
- `docs/ideas/README.md`, `docs/devlog.md`
- A smoke-test view at `/` returning a plain-text 200
- `README.md` (developer-facing quick start)

**Out of scope (for this IDEA, captured for future IDEAs):**

- Domain models for `Project` / `Task` (IDEA-002+)
- Auth UI / login / signup flow (separate IDEA)
- DRF API endpoints (separate IDEA; DRF is installed and registered but no viewsets)
- HTMX / Alpine / Bulma templates (separate IDEA per `django-frontend` skill)
- WebSocket consumers (Channels is wired; consumers come with whatever IDEA needs them)
- Celery / background workers (deferred per CLAUDE.md — wait for real async workload)
- CI/CD pipeline / GitHub Actions (separate IDEA)
- Production deployment config (separate IDEA via `/deployment` skill)
- nginx static-file aliasing (WhiteNoise covers static; nginx static can be tuned later)
- Daphne auto-reload tooling (manual `docker compose restart web` for the bootstrap)

**Explicit non-goals:**

- No host-side `python` / `pip` invocations anywhere in docs, Makefile, or scripts. Everything goes through `docker compose exec`. *(CLAUDE.md "no host-level installs")*
- No `runserver` in either dev or prod compose — Daphne directly, both environments. *(CLAUDE.md "dev mirrors production")*
- No pre-generated `users/migrations/0001_initial.py` checked in by hand. First-run instructions tell the developer to `make makemigrations users` once; the migration is then committed in the same `idea/001` branch on a follow-up commit.
- No backwards-compat shims, feature flags, or "in case we change our mind later" abstraction.

## Context & Research

### Existing code and patterns to reuse

- `CLAUDE.md` — single source of truth for stack + conventions; the plan must not contradict it.
- `docs/archive/2026-05-idea-001-django-docker-compose-skeleton/IDEA-001.md` — the IDEA body, especially the Proposal bullet list (1-to-1 with R1..R12 above).
- Empty `apps/{common,users,projects,tasks}/` packages already committed — kept and populated; not recreated.
- Existing `tasker/settings/` empty package — split into base/dev/prod inside this same dir.

### Institutional learnings (mind-vault rules in force)

- `RULE_git-safety` — work happens on `idea/001-django-docker-compose-skeleton`; PR targets `main`; human merges.
- `RULE_self-sweep-before-push` — Makefile must expose `make self-sweep PATHS=…`; pyflakes runs inside the `web` container.
- `RULE_rename-before-drop` — not directly invoked by this IDEA (no renames yet) but the plan establishes the file layout that future rename-aware refactors will respect.
- `RULE_cross-idea-amendments` — not directly invoked yet; the IDEA-001 archive dir is the bidirectional-doc anchor that later IDEAs amending these files will backref.
- `django-frontend` skill — referenced for future IDEAs; this plan only sets up the template-loader plumbing (`TEMPLATES` setting, root `templates/` dir creation deferred until first template lands).
- `surgical-tdd` skill — `pytest.ini` must support fully-qualified nodeid execution (`pytest path::Class::method`); no implicit collection-scope tricks.

### External references

- Django 5.2.x — STORAGES dict replaces deprecated `STATICFILES_STORAGE`.
- Channels 4.x — `daphne` is registered as an `INSTALLED_APP` (it must come before `django.contrib.staticfiles`) and `ASGI_APPLICATION` points at `tasker.asgi.application`.
- psycopg v3 (`psycopg[binary]==3.x`) — Django 4.2+ supports it natively; engine string stays `django.db.backends.postgresql`.

## Key Technical Decisions

- **Daphne directly in both dev and prod.** Matches CLAUDE.md "dev mirrors production". Tradeoff: no auto-reload in dev. Mitigation: `make` flow uses `docker compose restart web` after edits. Revisit only if pain is observed.
- **WhiteNoise for static, no nginx static aliasing.** Bootstrap-simple. nginx config stays a pure reverse proxy. Future IDEA may add nginx static aliasing if perf requires it.
- **psycopg v3 (`psycopg[binary]`)**, not psycopg2. Current modern driver; Django 5 supports it natively.
- **Custom User from day 1 with UUID pk.** Adding a custom user model after first migration is painful. UUID pk via explicit override on `User(AbstractUser)` — *not* via `BaseModel` inheritance, since `AbstractUser` already defines `id` and the MRO gets fiddly. `BaseModel` (`apps/common/models.py`) is for *new* models (Project, Task, etc.) in later IDEAs.
- **`apps/` dotted-package pattern.** AppConfig declarations use `name = "apps.users"` and `label = "users"`; `AUTH_USER_MODEL = "users.User"` (Django wants the short label, not the dotted name). INSTALLED_APPS entries are the AppConfig dotted path (`apps.users.apps.UsersConfig`) — keeps the label explicit.
- **Settings split base/dev/prod, env-driven via `python-dotenv`.** `DJANGO_SETTINGS_MODULE=tasker.settings.dev` by default in `.env.template`; prod compose override (future IDEA) flips to `tasker.settings.prod`.
- **First-run migration generation, not pre-committed.** The `users.User` model's initial migration is generated on first `make makemigrations users` after `make up`, then committed on this same branch as a follow-up commit. Avoids hand-typing a 200-line auto-generated file.
- **No domain models in this IDEA.** Explicitly: `apps/projects/models.py` and `apps/tasks/models.py` stay empty (registered AppConfig only). Their content belongs to IDEA-002+ so the first-loop dogfooding hits a clean handoff.
- **Single bootstrap commit for the runnable stack, then a follow-up commit for the users initial migration.** Keeps the runnable-stack diff atomic and bisectable; the migration commit is mechanical and self-contained.

## Open Questions

- **Q1. nginx host port.**
  - **Resolved (2026-05-19):** `80` on the host. `.env.template` ships `NGINX_HOST_PORT=80`; `compose.yml` maps `${NGINX_HOST_PORT:-80}:80`. Quick-start URL is `http://localhost/` (no port suffix).
  - **Trade-off:** Port 80 is privileged on Linux but Docker Desktop binds it fine on both macOS and Linux. Collision risk if another local service holds 80 — override via `.env` (e.g. `NGINX_HOST_PORT=8080`).

- **Q2. Postgres + Redis host port mapping.**
  - **Default:** Do not publish to host. Containers reach each other on the compose network; host-side `psql` / `redis-cli` go via `make psql` / `make redis-cli` (which `docker compose exec` into the service).
  - **Trade-off:** Slightly less convenient for host-installed GUI tools (DBeaver, etc.); but cleaner port hygiene and avoids 5432/6379 collisions with anything else on the host. Easy to add later if needed.

- **Q3. `make test` exit code when zero tests are collected.**
  - **Default:** Accept pytest exit code 5 ("no tests collected") as a warning the developer reads, not a `make` failure. Add a single placeholder test (e.g. `apps/common/tests/test_smoke.py` asserting `1 + 1 == 2`) so `make test` returns clean from day one.
  - **Trade-off:** Placeholder feels silly but proves the pytest pipeline works end-to-end. First real test in a later IDEA replaces it.

- **Q4. Pin exact dependency versions, or use ranges?**
  - **Default:** Pin exact versions in both `requirements/base.txt` and `requirements/dev.txt`. Reproducible Docker builds; predictable mind-vault verification cycles.
  - **Trade-off:** Manual bump cadence; mitigated by `dependabot-triage` skill when Dependabot is wired up (later IDEA).

- **Architect review 2026-05-19** — verdict: 🟢 ARCHITECTURALLY SOUND. Four findings, three folded into plan body (compose healthcheck timings, `tasker/routing.py` type annotation, `apps/__init__.py` confirmed present in seed). One deferred to a future tooling IDEA: Daphne lacks dev auto-reload — `docker compose restart web` is the workflow for IDEA-001; if pain becomes noticeable across later IDEAs, capture a `daphne-dev-autoreload` IDEA (likely `watchfiles`-based wrapper).

## Execution Sequence

Ordered commits on `idea/001-django-docker-compose-skeleton`. Each commit is bisectable on its own. The branch is already created and currently at the IDEA-move commit (the one this plan-emit step will produce).

### Commit 1 — `feat(stack): scaffold runnable Django + Channels + Postgres + Redis + nginx stack` ✅ c35f0bc

Single atomic commit landing the runnable stack. Files (grouped for readability):

**Container + orchestration**

1. `Dockerfile` — `python:3.12-slim` base; system deps (`build-essential`, `libpq-dev`, `curl`); `pip install -r requirements/dev.txt`; CMD invokes `daphne -b 0.0.0.0 -p 8000 tasker.asgi:application`.
2. `compose.yml` — services `db` (postgres:16-alpine, named volume `postgres_data`, healthcheck `pg_isready -U $$POSTGRES_USER -d $$POSTGRES_DB` with `interval: 5s`, `timeout: 3s`, `retries: 10`, `start_period: 10s`), `redis` (redis:7-alpine, named volume `redis_data`, healthcheck `redis-cli ping` with the same timing block), `web` (built from Dockerfile, env_file `.env`, source mounted, `depends_on` both healthy), `nginx` (nginx:alpine, host port `${NGINX_HOST_PORT:-80}:80`, mounts `docker/nginx/default.conf` read-only, `depends_on: web`). Explicit healthcheck timings keep cold-start `make up` to ~10–15s instead of the default ~90s on slow machines.
3. `.dockerignore` — `.git/`, `__pycache__/`, `*.pyc`, `.pytest_cache/`, `.idea/`, `.vscode/`, `.DS_Store`, `docs/archive/`, `node_modules/`.
4. `docker/nginx/default.conf` — single upstream `daphne` → `web:8000`; one `location /` block with `proxy_pass`, `proxy_http_version 1.1`, Host / X-Real-IP / X-Forwarded-For / X-Forwarded-Proto headers, Upgrade / Connection headers for WebSocket support, `proxy_read_timeout 86400`.

**Python deps + tooling**

5. `requirements/base.txt` — pinned: `Django==5.2.9`, `djangorestframework==3.15.2`, `channels==4.1.0`, `channels-redis==4.2.1`, `daphne==4.1.2`, `psycopg[binary]==3.2.3`, `redis==5.2.0`, `whitenoise==6.8.2`, `python-dotenv==1.0.1`.
6. `requirements/dev.txt` — `-r base.txt`, then `pytest==8.3.4`, `pytest-django==4.9.0`, `pyflakes==3.2.0`, `ipython==8.30.0`.
7. `pytest.ini` — `DJANGO_SETTINGS_MODULE = tasker.settings.dev`, `python_files = tests.py test_*.py *_tests.py`, `addopts = -ra --strict-markers`, `testpaths = apps tasker`.
8. `Makefile` — targets per R7. `self-sweep` follows RULE_self-sweep-before-push exactly: ensure pyflakes is installed in `web`, then `python -m pyflakes $(PATHS)`.
9. `.env.template` — `DJANGO_SETTINGS_MODULE`, `DJANGO_SECRET_KEY`, `DJANGO_DEBUG`, `DJANGO_ALLOWED_HOSTS`, `POSTGRES_*`, `REDIS_HOST`, `REDIS_PORT`, `NGINX_HOST_PORT`. Comments inline so the file is self-documenting.

**Django project**

10. `manage.py` — standard Django bootstrap, default `DJANGO_SETTINGS_MODULE=tasker.settings.dev`.
11. `tasker/__init__.py` — empty.
12. `tasker/settings/__init__.py` — empty.
13. `tasker/settings/base.py` — `INSTALLED_APPS` order: `daphne` first (per Channels docs), then Django built-ins, then `channels`, then `rest_framework`, then `apps.common.apps.CommonConfig`, `apps.users.apps.UsersConfig`, `apps.projects.apps.ProjectsConfig`, `apps.tasks.apps.TasksConfig`. `ASGI_APPLICATION = "tasker.asgi.application"`. `DATABASES` env-driven. `CHANNEL_LAYERS` Redis-backed. `CACHES` Redis-backed. `AUTH_USER_MODEL = "users.User"`. `STORAGES` dict with WhiteNoise as `staticfiles` backend. `MIDDLEWARE` includes `whitenoise.middleware.WhiteNoiseMiddleware` immediately after `SecurityMiddleware`. `TEMPLATES` standard config; `DIRS = [BASE_DIR / "templates"]` (dir not created in this IDEA — first template IDEA creates it).
14. `tasker/settings/dev.py` — `from .base import *`; `DEBUG = True`; `ALLOWED_HOSTS = ["*"]`.
15. `tasker/settings/prod.py` — `from .base import *`; `DEBUG = False`; `SECURE_PROXY_SSL_HEADER`, HSTS, secure cookies. Not wired into a compose override yet, but the file exists so the deployment IDEA has somewhere to land.
16. `tasker/asgi.py` — imports `get_asgi_application()` first (so Django settings load), then `ProtocolTypeRouter({"http": django_asgi_app, "websocket": URLRouter(websocket_urlpatterns)})`. The two `noqa: E402` are intentional — order matters.
17. `tasker/routing.py` — `from django.urls import URLPattern` then exports `websocket_urlpatterns: list[URLPattern] = []` (empty for now; first WS consumer IDEA appends). Typed list rather than bare `list` so future appenders get IDE/`mypy` signal.
18. `tasker/urls.py` — admin + root view.
19. `tasker/views.py` — `def home(request): return HttpResponse("tasker bootstrap OK\n", content_type="text/plain")`.

**Apps**

20. `apps/common/apps.py` — `CommonConfig(name="apps.common", label="common")`.
21. `apps/common/models.py` — `BaseModel(models.Model)` with `id = UUIDField(...)`, `created_at`, `updated_at`, `class Meta: abstract = True`.
22. `apps/users/apps.py` — `UsersConfig(name="apps.users", label="users")`.
23. `apps/users/models.py` — `class User(AbstractUser): id = UUIDField(primary_key=True, default=uuid.uuid4, editable=False)`.
24. `apps/users/admin.py` — register `User` with `UserAdmin`.
25. `apps/projects/apps.py` — `ProjectsConfig(name="apps.projects", label="projects")`. `models.py` and `admin.py` stay empty.
26. `apps/tasks/apps.py` — `TasksConfig(name="apps.tasks", label="tasks")`. `models.py` and `admin.py` stay empty.

**Placeholder test + docs**

27. `apps/common/tests/__init__.py` — empty.
28. `apps/common/tests/test_smoke.py` — single test asserting `1 + 1 == 2`. Resolves Q3.
29. `docs/ideas/README.md` — minimal index with "🚧 In Progress" + "💡 Backlog" + "✅ Complete" sections; lists IDEA-001 under In Progress with link to `../archive/2026-05-idea-001-django-docker-compose-skeleton/IDEA-001.md`.
30. `docs/devlog.md` — empty heading "# Devlog".
31. `VERSION` — `0.0.1`.
32. `README.md` — developer quick-start (clone → `cp .env.template .env` → `make up` → `make makemigrations users` → `make migrate` → curl localhost).

**Commit message**

```
feat(stack): scaffold runnable Django + Channels + Postgres + Redis + nginx stack

IDEA-001. Lands the minimum runnable surface: web (Daphne) + db
(Postgres 16) + redis (Redis 7) + nginx (alpine reverse proxy).
Django 5.2.9 with Channels 4 + DRF; settings split base/dev/prod;
apps/ dotted-package layout; custom User model with UUID pk;
BaseModel abstract in apps.common for future domain models.
Makefile shortcuts, pytest-django wired, .env.template tracked.

See docs/archive/2026-05-idea-001-django-docker-compose-skeleton/
2026-05-19-django-docker-compose-skeleton-plan.md for the full plan.
```

### Commit 2 — `feat(users): initial migration for custom User model` ✅ 1700922

After commit 1 lands, run inside the `web` container:

```bash
make up
make makemigrations users
```

This generates `apps/users/migrations/0001_initial.py`. Commit just that file with the message above. Single mechanical commit; no other changes ride along.

### Commit 3 — `docs(idea-001): update ideas index to reflect in-progress`

The IDEA-move commit (this `/plan` step's commit) updates the README; this entry exists in case any post-plan tweaks to the index are needed during `/work`.

## Verification

After commit 2 lands on `idea/001-django-docker-compose-skeleton`:

```bash
# Bring up the stack
cp .env.template .env       # one-time; .env is gitignored
make up
make ps                     # expect 4 services: db, redis, web, nginx — all healthy

# Apply migrations
make migrate                # expect: applies auth, contenttypes, sessions, admin, users (0001_initial)

# Smoke-test the HTTP path: nginx → daphne → Django
curl -i http://localhost/
# expect: HTTP/1.1 200 OK
#         Content-Type: text/plain
#         body: "tasker bootstrap OK\n"

# Admin page reachable
curl -i http://localhost/admin/login/
# expect: HTTP/1.1 200 OK, HTML login page

# Tests run clean
make test
# expect: 1 passed (apps/common/tests/test_smoke.py)

# Self-sweep clean
make self-sweep PATHS="apps tasker"
# expect: no output (pyflakes happy)

# WebSocket upgrade headers reach Daphne (sanity-check the nginx config)
curl -i -N -H "Connection: Upgrade" -H "Upgrade: websocket" \
     -H "Sec-WebSocket-Version: 13" \
     -H "Sec-WebSocket-Key: dGhlIHNhbXBsZSBub25jZQ==" \
     http://localhost/ws/nonexistent/
# expect: HTTP/1.1 500 with web-container log line
#         "WSCONNECTING /ws/nonexistent/" followed by Channels'
#         `ValueError: No route found for path 'ws/nonexistent/'.`
#         (empty websocket_urlpatterns → no route → Channels raises).
#         The WSCONNECTING log is the positive signal — Daphne saw
#         the upgrade. Anything other than HTTP 500 + a WSCONNECTING
#         log line means nginx stripped headers (would be 200/400/404
#         from the HTTP path) and the nginx config is broken.
```

If every line above passes, the IDEA is complete; proceed to `/wrap`.

---

**Status:** ready — architect-reviewed 2026-05-19 (🟢 SOUND). Cleared for `/work`.
