# SWYNEX assumptions

## Task 4 — Local simulation

- One operator runs the script at a time in a writable deployment directory. The active CSV is disposable.
- Bash, Python 3 and GNU coreutils are available. Task 3 Docker tooling is optional.
- The supplied practice CSV provides the baseline for each run. The completed validation template records observations separately.

## Inherited assumptions from Tasks 1–3

### Project context
This is a simulated delivery pipeline project using SWYNEX-supplied
synthetic practice data. No production systems or real customer data
are involved.

### Input schema
The supplied CSV contains:
- run_id: Synthetic identifier, preserved as text.
- stage: Fictional delivery stage.
- status: Fictional status.
- duration_seconds: Duration measured in seconds.
- version: Version identifier.

### Reused implementation
The Task 1 CSV validator was reused as the foundation.
The original supplied datasets were preserved.

### Validation constraints
- Required fields must not be empty.
- CSV headers must match the supplied schema.
- Duration must be an integer.
- Negative duration values are rejected.
- Empty datasets are rejected.

The non-negative duration constraint is an implementation
assumption, not an explicit restriction in the supplied dictionary.

### CI decisions
- pytest is used for automated functional tests.
- Ruff is used for linting and formatting checks.
- GitHub Actions automates the quality gates.
- CI runs on pushes and pull requests targeting main, develop and feature/task-2-ci-tests.
- Development dependencies are isolated using a virtual environment.

### Test scenarios
T01: Normal supplied dataset.
T02: Empty synthetic CSV.
T03: Synthetic negative-duration CSV.

Additional automated tests cover missing input and invalid
duration format.

### Limitations
- Synthetic data only.
- No real delivery service integration.
- The inherited CI workflow performs no deployment.
- GitHub Actions results must be verified remotely.
- CI does not deploy application code.

### Integrity
Original supplied files are retained under data/input.
The working copy is stored separately under data/output.
