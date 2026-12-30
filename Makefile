
.PHONY: api-install api-run api-test api-migrate mobile-get mobile-run mobile-test mock-install mock-run

# Backend
api-install:
	cd services/bff-mobile && python -m venv .venv && . .venv/bin/activate && pip install -r requirements/dev.txt

api-run:
	cd services/bff-mobile && . .venv/bin/activate && flask run --debug

api-test:
	cd services/bff-mobile && . .venv/bin/activate && pytest

api-migrate:
	cd services/bff-mobile && . .venv/bin/activate && flask db upgrade

# Mobile
mobile-get:
	cd apps/mobile && flutter pub get

mobile-run:
	cd apps/mobile && flutter run

mobile-test:
	cd apps/mobile && flutter test

# OpenAPI Mock Server
mock-install:
	cd apps/tools/mock-server && npm ci

mock-run:
	cd apps/tools/mock-server && npm run mock
