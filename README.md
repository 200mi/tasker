# tasker

A simple project/task manager built with Django, deployable via Docker Compose. Primary purpose: testbed for the mind-vault sprint workflow.

See [`CLAUDE.md`](CLAUDE.md) for the agent-facing guide (stack, conventions, branch policy).

## Quick start

```bash
cp .env.template .env
make up
make makemigrations users    # first-run only — generates users.0001_initial
make migrate
curl http://localhost/       # → "tasker bootstrap OK"
```

If port 80 is already taken on your host, set `NGINX_HOST_PORT=8080` (or similar) in `.env` before `make up`.

## Useful targets

- `make up` / `make down` — bring the stack up / down
- `make ps` / `make logs` — status + tail logs
- `make shell` — bash inside the `web` container
- `make migrate` / `make makemigrations`
- `make createsuperuser`
- `make test ARGS="-x apps/common"` — pytest inside `web` (`ARGS` is forwarded)
- `make self-sweep PATHS="apps tasker"` — pyflakes per `RULE_self-sweep-before-push`
- `make psql` / `make redis-cli` — open clients against the stack's services

## Stack

- Django 5.2.9 + DRF
- Channels 4 + Daphne (single ASGI server; HTTP + WebSocket)
- PostgreSQL 16, Redis 7
- nginx (alpine) as reverse proxy in front of Daphne
- WhiteNoise for static in dev (nginx static aliasing TBD via future IDEA)

Everything runs in Docker. No host-level Python or pip installs needed.

## Mind-vault layout

- `docs/ideas/` — backlog / parked / discarded ideas (atomic `IDEA-NNN-<slug>.md`)
- `docs/ideas/README.md` — current index (in-progress + backlog + complete)
- `docs/archive/YYYY-MM-idea-NNN-<slug>/` — per-IDEA plan, IDEA file, devlog amendments, README
- `docs/devlog.md` — chronological devlog (`/wrap` appends)
- `VERSION` — single-line semver; `/wrap` checks for bump-worthiness
