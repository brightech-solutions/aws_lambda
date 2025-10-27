.PHONY: help install test test-unit test-integration test-coverage clean lint format

help:
	@echo "Available commands:"
	@echo "  make install         - Install dependencies"
	@echo "  make install-test    - Install test dependencies"
	@echo "  make test           - Run all tests"
	@echo "  make test-unit      - Run unit tests only"
	@echo "  make test-integration - Run integration tests only"
	@echo "  make test-coverage  - Run tests with coverage report"
	@echo "  make clean          - Clean up generated files"
	@echo "  make lint           - Run linting"
	@echo "  make format         - Format code"

install:
	pip install -r requirements.txt

install-test:
	pip install -r requirements-test.txt

test:
	pytest tests/

test-unit:
	pytest tests/ -m unit

test-integration:
	pytest tests/ -m integration

test-coverage:
	pytest tests/ --cov=. --cov-report=term-missing --cov-report=html
	@echo "Coverage report generated in htmlcov/index.html"

test-verbose:
	pytest tests/ -vv

clean:
	find . -type d -name __pycache__ -exec rm -rf {} + 2>/dev/null || true
	find . -type f -name "*.pyc" -delete
	rm -rf .pytest_cache/
	rm -rf htmlcov/
	rm -rf .coverage
	rm -rf *.egg-info
	rm -f lambda_function.zip

lint:
	python -m pylint index.py

format:
	python -m black index.py tests/
	python -m isort index.py tests/

package:
	@echo "Creating deployment package..."
	@rm -f lambda_function.zip
	@if [ -f requirements.txt ]; then pip install -r requirements.txt -t package/; fi
	@cp index.py package/ 2>/dev/null || cp index.py ./
	@cd package 2>/dev/null && zip -r ../lambda_function.zip . || zip -r lambda_function.zip index.py
	@rm -rf package/
	@echo "Package created: lambda_function.zip"