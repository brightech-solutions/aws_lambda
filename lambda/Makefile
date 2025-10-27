.PHONY: help venv install test test-unit test-integration test-coverage clean lint format

# Detect if we're in a virtual environment
VENV_ACTIVE := $(VIRTUAL_ENV)

# Python commands - use venv if it exists and we're not already in one
ifeq ($(VENV_ACTIVE),)
	ifneq ($(wildcard venv/bin/python),)
		PYTHON := venv/bin/python
		PIP := venv/bin/pip
		PYTEST := venv/bin/pytest
	else
		PYTHON := python3
		PIP := pip3
		PYTEST := pytest
	endif
else
	PYTHON := python
	PIP := pip
	PYTEST := pytest
endif

help:
	@echo "Available commands:"
	@echo "  make venv           - Create virtual environment"
	@echo "  make install        - Install dependencies"
	@echo "  make install-test   - Install test dependencies"
	@echo "  make test           - Run all tests"
	@echo "  make test-unit      - Run unit tests only"
	@echo "  make test-integration - Run integration tests only"
	@echo "  make test-coverage  - Run tests with coverage report"
	@echo "  make clean          - Clean up generated files"
	@echo "  make lint           - Run linting"
	@echo "  make format         - Format code"
	@echo ""
	@echo "First time setup:"
	@echo "  1. make venv        - Create virtual environment"
	@echo "  2. make install-test - Install test dependencies"
	@echo "  3. make test        - Run tests"

venv:
	@echo "Creating virtual environment..."
	@python3 -m venv venv
	@echo "Virtual environment created."
	@echo "To activate it manually, run: source venv/bin/activate"

install:
	@if [ ! -d "venv" ] && [ -z "$(VENV_ACTIVE)" ]; then \
		echo "No virtual environment found. Creating one..."; \
		make venv; \
	fi
	@echo "Installing dependencies..."
	@$(PIP) install -r requirements.txt

install-test:
	@if [ ! -d "venv" ] && [ -z "$(VENV_ACTIVE)" ]; then \
		echo "No virtual environment found. Creating one..."; \
		make venv; \
	fi
	@echo "Installing test dependencies..."
	@$(PIP) install -r requirements-test.txt
	@echo "Test dependencies installed successfully!"

test:
	@if [ ! -f "$(PYTEST)" ] && [ ! -x "$$(which $(PYTEST) 2>/dev/null)" ]; then \
		echo "Error: pytest not found. Run 'make install-test' first."; \
		exit 1; \
	fi
	$(PYTEST) tests/

test-unit:
	@if [ ! -f "$(PYTEST)" ] && [ ! -x "$$(which $(PYTEST) 2>/dev/null)" ]; then \
		echo "Error: pytest not found. Run 'make install-test' first."; \
		exit 1; \
	fi
	$(PYTEST) tests/ -m unit

test-integration:
	@if [ ! -f "$(PYTEST)" ] && [ ! -x "$$(which $(PYTEST) 2>/dev/null)" ]; then \
		echo "Error: pytest not found. Run 'make install-test' first."; \
		exit 1; \
	fi
	$(PYTEST) tests/ -m integration

test-coverage:
	@if [ ! -f "$(PYTEST)" ] && [ ! -x "$$(which $(PYTEST) 2>/dev/null)" ]; then \
		echo "Error: pytest not found. Run 'make install-test' first."; \
		exit 1; \
	fi
	$(PYTEST) tests/ --cov=. --cov-report=term-missing --cov-report=html
	@echo "Coverage report generated in htmlcov/index.html"

test-verbose:
	@if [ ! -f "$(PYTEST)" ] && [ ! -x "$$(which $(PYTEST) 2>/dev/null)" ]; then \
		echo "Error: pytest not found. Run 'make install-test' first."; \
		exit 1; \
	fi
	$(PYTEST) tests/ -vv

clean:
	find . -type d -name __pycache__ -exec rm -rf {} + 2>/dev/null || true
	find . -type f -name "*.pyc" -delete
	rm -rf .pytest_cache/
	rm -rf htmlcov/
	rm -rf .coverage
	rm -rf *.egg-info
	rm -f lambda_function.zip

lint:
	$(PYTHON) -m pylint index.py

format:
	$(PYTHON) -m black index.py tests/
	$(PYTHON) -m isort index.py tests/

package:
	@echo "Creating deployment package..."
	@rm -f lambda_function.zip
	@if [ -f requirements.txt ]; then pip install -r requirements.txt -t package/; fi
	@cp index.py package/ 2>/dev/null || cp index.py ./
	@cd package 2>/dev/null && zip -r ../lambda_function.zip . || zip -r lambda_function.zip index.py
	@rm -rf package/
	@echo "Package created: lambda_function.zip"