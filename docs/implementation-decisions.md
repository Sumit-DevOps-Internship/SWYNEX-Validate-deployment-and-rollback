# SWYNEX implementation decisions

## Task 4 — Local deployment and rollback

One Bash script stages replacements and reuses the Python validator at a single active path. The separate synthetic candidate tests rejection after activation. A temporary copy supports recovery within one run. A matching SHA-256 verifies content identity alongside functional validation.

The [completed template](../data/input/validation-template.csv) records test verdicts. The [Task 4 evidence](../evidence/deployment/) separates validator rejection from overall script success.

## Task 3 — Containerization

The [non-root Docker image](containerization.md) packages the validator for one-shot execution. Task 4 runs the validator locally.

## Tasks 1–2 — Inherited validator and CI

### 1. Reuse of Task 1
Reused the existing CSV validator and supplied input datasets
instead of rebuilding the project from scratch.

### 2. Python and pytest
Python was selected for CSV validation.
pytest provides automated functional testing.

### 3. Ruff
Ruff provides Python linting and formatting checks.
Rules E, F and I are enabled.

### 4. GitHub Actions
GitHub Actions runs lint, formatting and pytest checks
on pushes and pull requests targeting main, develop and feature/task-2-ci-tests.

### 5. Dependency isolation
Development dependencies are installed in a local virtual
environment. The CI runner installs them independently.

### 6. Test design
Five automated tests cover normal input, empty input,
negative duration, missing input and invalid duration format.

### 7. Evidence
Three validator execution logs are retained separately.
Validation results distinguish expected validator failures
from successful test-case verification.

### 8. Scope limitations
Task 2 focused on CI quality gates.
It does not build, deploy or integrate with a real
delivery platform.
