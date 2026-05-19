# Devlog

Chronological notes appended by `/wrap` after each IDEA ships. Newest first.

## 2026-05-19 — IDEA-001: Django + Docker Compose Skeleton (v0.1.0)

**Version**: `0.0.1` → `0.1.0` — marks the "first runnable surface" milestone. 0.0.x was skeleton-only; 0.1.x is the band for first-usable iterations until a clearer adopter milestone bumps to 0.2.0+.


**Scope**: First runnable surface for `tasker`. Greenfield bootstrap of a Django stack deployable via Docker Compose, structured as the testbed for the mind-vault sprint workflow.

### What shipped

- **Container orchestration**: `compose.yml` with four services (`web` Daphne, `db` postgres:16-alpine, `redis` redis:7-alpine, `nginx` alpine) wired via `depends_on: service_healthy` on the two data services. Explicit healthcheck timings (`interval: 5s`, `start_period: 10s`, `retries: 10`) so cold-start `make up` settles in ~10–15s.
- **Reverse proxy**: `docker/nginx/default.conf` proxies all of `/` to the `daphne` upstream with WebSocket upgrade headers preserved (verified: `WSCONNECTING /ws/...` log on the WS probe path).
- **Django project**: `tasker/` package with `settings/{base,dev,prod}.py` (env-driven via `python-dotenv`), `asgi.py` registering both `http` and `websocket` ProtocolTypeRouters, `routing.py` exporting `websocket_urlpatterns: list[URLPattern]`, `urls.py` + `views.py` carrying a smoke-test `/` returning `tasker bootstrap OK`.
- **Apps layout** under `apps/` (dotted-package convention): `apps.common` (`BaseModel` abstract — UUID pk + timestamps), `apps.users` (custom `User(AbstractUser)` with UUID pk; admin registered), and registered-but-empty `apps.projects` / `apps.tasks` AppConfigs for future IDEAs. `AUTH_USER_MODEL = "users.User"`.
- **Makefile**: `up`, `down`, `build`, `rebuild`, `logs`, `ps`, `shell`, `test`, `migrate`, `makemigrations`, `createsuperuser`, `self-sweep`, `psql`, `redis-cli`. `self-sweep` follows `RULE_self-sweep-before-push` (pyflakes via `docker compose exec`).
- **Tooling**: pinned `requirements/{base,dev}.txt` (Django 5.2.9, Channels 4.1, Daphne 4.1, psycopg[binary] 3.2, redis 5.2, channels-redis 4.2, DRF 3.15.2, whitenoise 6.8, python-dotenv 1.0, plus pytest + pytest-django + pyflakes + ipython in dev). `pytest.ini` configured for `DJANGO_SETTINGS_MODULE=tasker.settings.dev`, testpaths `apps tasker`. One placeholder smoke test in `apps/common/tests/` keeps `make test` green from day one.
- **Mind-vault layout**: `docs/ideas/README.md` (index), `docs/archive/` (with this IDEA's archive dir), `docs/devlog.md` (this file), `VERSION` (`0.0.1`). `.env.template` tracked; real `.env` stays gitignored.

### Infrastructure fixes landed in the same PR

- `tasker/settings/dev.py` + `prod.py` originally used `from .base import *` (canonical Django pattern); pyflakes false-positives every wildcard import. Restructured both to use an explicit `from . import base` + attribute-copy loop over uppercase names. Same semantics, pyflakes-clean — satisfies `RULE_self-sweep-before-push` without per-file suppression.
- Plan's WS-upgrade-probe expected response was 404; actual response with an empty `URLRouter([])` is 500 + `WSCONNECTING` log line + `ValueError: No route found`. Plan amended to record the correct positive signal (the log line — anything other than a Channels-protocol error would mean nginx stripped headers).

### Verification (all green on the running stack)

- `GET /` via nginx → Daphne → Django → 200, body `tasker bootstrap OK`
- `GET /admin/login/` → 200
- `make test` → 1 passed
- `make self-sweep PATHS="apps tasker"` → exit 0
- WS upgrade probe → HTTP 500 + `WSCONNECTING` confirmed in `web` logs (upgrade headers preserved by nginx)

### Related

- [IDEA-001 archive](archive/2026-05-idea-001-django-docker-compose-skeleton/IDEA-001.md)
- [Plan](archive/2026-05-idea-001-django-docker-compose-skeleton/2026-05-19-django-docker-compose-skeleton-plan.md)
- Architect review: 🟢 ARCHITECTURALLY SOUND (four findings folded into plan body; one deferred to a future "daphne dev autoreload" tooling IDEA)
