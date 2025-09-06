# Makefile for Log Analytics Pipeline

.PHONY: help setup up down logs status clean test lint format

# Default target
help:
	@echo "Available commands:"
	@echo "  setup     - Create project structure and install dependencies"
	@echo "  up        - Start all services with Docker Compose"
	@echo "  down      - Stop all services"
	@echo "  logs      - Show logs from all services"
	@echo "  status    - Show status of all services"
	@echo "  clean     - Remove all containers and volumes"
	@echo "  test      - Run tests"
	@echo "  lint      - Run linting"
	@echo "  format    - Format code"
	@echo "  install   - Install Python dependencies"
	@echo "  dev       - Start in development mode"

# Project setup
setup:
	@echo "Setting up project structure..."
	mkdir -p data_generators processors config monitoring kibana/dashboards tests logs
	touch data_generators/__init__.py processors/__init__.py monitoring/__init__.py tests/__init__.py
	@echo "Project structure created!"

# Install dependencies
install:
	pip3 install -r requirements.txt

# Docker operations
up:
	docker-compose up -d
	@echo "Services starting... This may take a few minutes."
	@echo "Elasticsearch will be available at: http://localhost:9200"
	@echo "Kibana will be available at: http://localhost:5601"

down:
	docker-compose down

# Development mode (with rebuild)
dev:
	docker-compose up --build

# Show logs
logs:
	docker-compose logs -f

logs-elastic:
	docker-compose logs -f elasticsearch

logs-kibana:
	docker-compose logs -f kibana

logs-redis:
	docker-compose logs -f redis

logs-generator:
	docker-compose logs -f log-generator

# Check status
status:
	docker-compose ps
	@echo ""
	@echo "Health checks:"
	@curl -s http://localhost:9200/_cluster/health?pretty || echo "Elasticsearch not ready"
	@curl -s http://localhost:5601/api/status || echo "Kibana not ready"

# Clean up
clean:
	docker-compose down -v --remove-orphans
	docker system prune -f

# Clean everything including images
clean-all:
	docker-compose down -v --remove-orphans
	docker system prune -af

# Testing
test:
	python -m pytest tests/ -v

test-coverage:
	python -m pytest tests/ --cov=. --cov-report=html

# Code quality
lint:
	flake8 . --count --select=E9,F63,F7,F82 --show-source --statistics
	flake8 . --count --exit-zero --max-complexity=10 --max-line-length=127 --statistics

format:
	black .
	isort .

# Quick checks
check-elastic:
	@echo "Checking Elasticsearch..."
	@curl -s http://localhost:9200/_cluster/health?pretty

check-kibana:
	@echo "Checking Kibana..."
	@curl -s http://localhost:5601/api/status

# Reset indices (WARNING: This deletes all data)
reset-indices:
	@echo "WARNING: This will delete all log data!"
	@read -p "Are you sure? (y/N): " confirm && [ "$$confirm" = "y" ]
	curl -X DELETE "localhost:9200/logs-*"

# Show useful URLs
info:
	@echo "Service URLs:"
	@echo "  Elasticsearch: http://localhost:9200"
	@echo "  Kibana: http://localhost:5601"
	@echo "  Redis: localhost:6379"
	@echo ""
	@echo "Useful Elasticsearch endpoints:"
	@echo "  Health: http://localhost:9200/_cluster/health"
	@echo "  Indices: http://localhost:9200/_cat/indices?v"
	@echo "  Nodes: http://localhost:9200/_cat/nodes?v"