.PHONY: mypy-check lint format format-check install

install:
	@#@ Install env variables
	cp .env.example .env

.PHONY: prereq
prereq:
	test -f .env || echo >> .env
	docker network create deps-network || true

.PHONY: build
build:
	docker compose build

mypy-check:
	@#@ Run typechecking using mypy
	docker compose run --rm async-datasource mypy deps_async_datasource --ignore-missing-imports

lint:
	@#@ Run linter
	docker compose run --rm async-datasource flake8 deps_async_datasource

format:
	docker compose run --rm --no-deps async-datasource black --exclude 'vendors' -l 120 .
	docker compose run --rm --no-deps async-datasource isort --settings-path /app/setup.cfg .

format-check:
	docker compose run --rm --no-deps async-datasource black --exclude 'vendors' -l 120 --check .
	docker compose run --rm --no-deps async-datasource isort --settings-path /app/setup.cfg --check-only .

tests-unit:
	docker compose -f docker-compose.yml run --rm --no-deps async-datasource pytest -vv -x tests/unit

tests-integration:
	docker compose -f docker-compose.yml rm -f
	docker compose -f docker-compose.yml up -d test-database
	docker compose -f docker-compose.yml run --rm migrator update
	docker compose -f docker-compose.yml run --rm async-datasource pytest -s -vv -x tests/integration
	docker compose -f docker-compose.yml down
	docker compose -f docker-compose.yml rm -f

tests: | tests-unit tests-integration

shell:
	@#@ Open poetry shell
	docker compose run --rm async-datasource bash

ci: | prereq format-check lint mypy-check tests
	@#@ Run CI checks
	@echo "Done"

clean:
	@#@ Clean junk files
	find . -name \*.pyc -delete
	find . -name __pycache__ -exec rm -rf {} \;
	rm -rf *.egg-info
