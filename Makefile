.PHONY: up down build rebuild logs ps shell test migrate makemigrations createsuperuser self-sweep psql redis-cli

up:
	docker compose up -d

down:
	docker compose down

build:
	docker compose build

rebuild:
	docker compose build --no-cache

logs:
	docker compose logs -f

ps:
	docker compose ps

shell:
	docker compose exec web bash

test:
	docker compose exec -T web pytest $(ARGS)

migrate:
	docker compose exec -T web python manage.py migrate

makemigrations:
	docker compose exec -T web python manage.py makemigrations $(ARGS)

createsuperuser:
	docker compose exec web python manage.py createsuperuser

self-sweep:
	@docker compose exec -T web pip install --quiet pyflakes 2>/dev/null || true
	@docker compose exec -T web python -m pyflakes $(PATHS)

psql:
	docker compose exec db psql -U $${POSTGRES_USER:-tasker} -d $${POSTGRES_DB:-tasker}

redis-cli:
	docker compose exec redis redis-cli
