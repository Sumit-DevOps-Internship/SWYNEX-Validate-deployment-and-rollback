# SWYNEX – Containerize Demo

## 1. Project Overview

This project containerizes the simulated Delivery Pipeline validator using Docker.

It builds on the previous CI testing task and packages the existing Python CSV validation application into a Docker image.

The container:
- Uses the official `python:3.14-slim` base image.
- Runs the validator as a non-root user (`appuser`).
- Accepts a CSV file path through a command-line argument.
- Supports read-only input bind mounts.
- Returns the validator's exit code to the host.

This is a synthetic learning project, not a production delivery pipeline.

## 2. Technology Stack

- Python 3.14
- Docker Engine
- Docker Compose (available in the development environment; not required to run this container)
- pytest
- Ruff
- Git and GitHub
- GitHub Actions

## 3. Repository Structure

```text
.
├── .dockerignore
├── Dockerfile
├── .github/
│   └── workflows/
│       └── ci.yml
├── data/
│   ├── input/
│   └── output/
├── docs/
│   ├── assumptions.md
│   ├── containerization.md
│   └── implementation-decisions.md
├── evidence/
│   ├── T01-output.log
│   ├── T01-exitcode.txt
│   ├── T02-output.log
│   ├── T02-exitcode.txt
│   ├── T03-output.log
│   ├── T03-exitcode.txt
│   ├── identity-output.log
│   └── identity-exitcode.txt
├── tests/
├── validation/
│   ├── test-inputs/
│   ├── validate_data.py
│   └── validation-results.csv
├── .gitignore
├── pyproject.toml
├── requirements-dev.txt
└── README.md
```

## 4. Prerequisites

The following tools are required to build and run the container:

- Docker Engine installed and running.
- Permission to execute Docker commands.
- The repository cloned locally.
- The supplied project input files available in the repository.

Verify Docker installation:

```bash
docker --version
docker info
```

## 5. Build the Docker Image

From the repository root, execute:

```bash
docker build -t swynex-validator .
```

This builds the image using the repository's Dockerfile and tags it as `swynex-validator`.

Verify the image:

```bash
docker image ls swynex-validator
```

Inspect the configured runtime user:

```bash
docker image inspect swynex-validator \
  --format 'Configured user: {{.Config.User}}'
```

Observed configuration: `appuser`.

## 6. Non-Root Container Execution

The Dockerfile creates:
- User: `appuser`
- UID: `1000`
- Group: `appgroup`
- GID: `1000`

Verify the actual container process identity:

```bash
docker run --rm --entrypoint id swynex-validator
```

Observed output:

```text
uid=1000(appuser) gid=1000(appgroup) groups=1000(appgroup)
```

Evidence:
- `evidence/identity-output.log`
- `evidence/identity-exitcode.txt`

Running as a non-root user follows the principle of least privilege and reduces the privileges available to the application.

## 7. Environment Configuration

The Dockerfile defines two environment variables:

| Variable | Purpose |
|---|---|
| `PYTHONDONTWRITEBYTECODE=1` | Prevents Python from generating `.pyc` files. |
| `PYTHONUNBUFFERED=1` | Makes application output available promptly through stdout and stderr. |

No application-specific environment variables are required. The input CSV path is provided through the command-line argument.

## 8. Running the Validator

The input directory is mounted read-only inside the container.

Execute:

```bash
docker run --rm \
  --mount type=bind,source="$(pwd)/data/input",target=/app/data/input,readonly \
  swynex-validator \
  /app/data/input/practice-data.csv
```

Observed output:

```text
RESULT: PASS
Validation successful. Records checked: 24
```

The read-only mount prevents the container from accidentally modifying the host's input data.

## 9. Container Validation Results

Three validation cases were executed against the container.

| Test ID | Input file | Expected result | Observed result | Exit code | Outcome |
|---|---|---|---|---|---|
| T01 | `data/input/practice-data.csv` | PASS | PASS (24 records) | 0 | PASS |
| T02 | `validation/test-inputs/empty.csv` | FAIL | Empty input rejected | 1 | PASS |
| T03 | `validation/test-inputs/invalid-duration.csv` | FAIL | Negative duration rejected | 1 | PASS |

A negative test is considered successful when the validator correctly rejects the invalid input and returns the expected exit code.

### Evidence files

| Test | Output evidence | Exit-code evidence |
|---|---|---|
| T01 | `evidence/T01-output.log` | `evidence/T01-exitcode.txt` |
| T02 | `evidence/T02-output.log` | `evidence/T02-exitcode.txt` |
| T03 | `evidence/T03-output.log` | `evidence/T03-exitcode.txt` |
| Identity | `evidence/identity-output.log` | `evidence/identity-exitcode.txt` |

These files contain the recorded execution outputs and exit codes.

## 10. Existing CI Quality Gates

The CI workflow inherited from the previous task is retained.

It includes:
- pytest for automated testing.
- Ruff for linting.
- Ruff format checks.
- GitHub Actions for CI execution.

The workflow is located at:

`.github/workflows/ci.yml`

The existing workflow triggers on pushes and pull requests targeting:
- `main`
- `develop`
- `feature/task-2-ci-tests`

The Task 3 branch, `feature/task-3-containerization`, is not currently included in the workflow trigger configuration.

Development dependencies are listed in `requirements-dev.txt`.

## 11. Current Limitations

- The validator accepts a single CSV file path.
- Batch processing and automatic directory scanning are not supported.
- Application-specific environment-variable configuration is not implemented.
- The application runs synchronously and exits after validation.
- The container does not generate output files.
- The runtime image does not include pytest or Ruff because they are development-time tools.

## 12. Additional Documentation

For further implementation details, refer to:

- `docs/assumptions.md`
- `docs/implementation-decisions.md`
- `docs/containerization.md`
- `validation/validation-results.csv`

Note: `validation/validation-results.csv` retains the validation records from the preceding task. Task 3 container execution results are documented separately in the evidence files listed in Section 9.
