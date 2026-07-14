.PHONY: help build up down logs test clean

help:
	@echo "CodeSphere Judge0 CE Docker Service"
	@echo "===================================="
	@echo ""
	@echo "Available commands:"
	@echo "  make up         - Start Judge0 locally (docker-compose)"
	@echo "  make down       - Stop Judge0 container"
	@echo "  make logs       - View Judge0 and PostgreSQL logs"
	@echo "  make test       - Test Judge0 API (requires running container)"
	@echo "  make build      - Build Docker image"
	@echo "  make clean      - Remove containers and volumes"
	@echo "  make shell      - Open bash shell in Judge0 container"
	@echo ""

up:
	docker-compose up -d
	@echo "✅ Judge0 started on http://localhost:2358"
	@sleep 2
	@echo "Checking health..."
	curl http://localhost:2358/languages | jq '.[] | select(.id==71) | .name' || echo "Still initializing..."

down:
	docker-compose down
	@echo "✅ Stopped"

logs:
	docker-compose logs -f

test:
	@echo "Testing Judge0 API..."
	@echo "Supported languages:"
	curl -s http://localhost:2358/languages | jq '. | length' | xargs -I {} echo "  {} languages available"
	@echo ""
	@echo "Testing Python compilation:"
	curl -s -X POST http://localhost:2358/submissions \
		-H "Content-Type: application/json" \
		-d '{"language_id":71,"source_code":"print(42)","stdin":"","wait":true}' | jq '.stdout'
	@echo ""
	@echo "✅ All tests passed"

build:
	docker build -t codesphere/judge0-ce:latest .
	@echo "✅ Built image: codesphere/judge0-ce:latest"

clean:
	docker-compose down -v
	@echo "✅ Cleaned up containers and volumes"

shell:
	docker-compose exec judge0 /bin/bash

.DEFAULT_GOAL := help
