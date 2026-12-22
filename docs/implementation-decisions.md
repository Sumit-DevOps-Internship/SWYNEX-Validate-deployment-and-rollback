# Implementation Decisions – Task 2

## 1. Reuse of Task 1
Reused the existing CSV validator and supplied input datasets
instead of rebuilding the project from scratch.

## 2. Python and pytest
Python was selected for CSV validation.
pytest provides automated functional testing.

## 3. Ruff
Ruff provides Python linting and formatting checks.
Rules E, F and I are enabled.

## 4. GitHub Actions
GitHub Actions runs lint, formatting and pytest checks
on pushes and pull requests targeting main and develop.

## 5. Dependency isolation
Development dependencies are installed in a local virtual
environment. The CI runner installs them independently.

## 6. Test design
Five automated tests cover normal input, empty input,
negative duration, missing input and invalid duration format.

## 7. Evidence
Three validator execution logs are retained separately.
Validation results distinguish expected validator failures
from successful test-case verification.

## 8. Scope limitations
This project demonstrates CI quality gates only.
It does not build, deploy or integrate with a real
delivery platform.
