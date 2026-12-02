.PHONY: api-install api-run api-test api-migrate mobile-get mobile-run mobile-test

api-install:
	cd services/bff-mobile && python -m venv .venv && . .venv/bin/activate && pip install -r requirements/dev.txt
api-run:
	cd services/bff-mobile && . .venv/bin/activate && flask run --debug
api-test:
	cd services/bff-mobile && . .venv/bin/activate && pytest
api-migrate:
	cd services/bff-mobile && . .venv/bin/activate && flask db upgrade
mobile-get:
	cd apps/mobile && flutter pub get
mobile-run:
	cd apps/mobile && flutter run
mobile-test:
	cd apps/mobile && flutter test
