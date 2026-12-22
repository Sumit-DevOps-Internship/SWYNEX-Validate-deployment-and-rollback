# Containerization Documentation

## 1. Base Image Selection

- **`python:3.14-slim`** was selected because the project uses Python 3.14. The slim variant provides the Python runtime and standard library required for CSV parsing while keeping the container image smaller than the full Python image.
- Using a smaller base image helps reduce unnecessary packages and the potential attack surface.

## 2. Dockerfile Structure

The Dockerfile contains the following instructions:

- **`FROM python:3.14-slim`** – Uses the official Python 3.14 slim image as the base image.
- **`ENV PYTHONDONTWRITEBYTECODE=1`** – Prevents Python from generating `.pyc` bytecode files.
- **`ENV PYTHONUNBUFFERED=1`** – Makes standard output and standard error unbuffered so application messages appear promptly in container logs.
- **`RUN groupadd ... useradd`** – Creates a dedicated group named `appgroup` with GID 1000 and a non-root user named `appuser` with UID 1000.
- **`WORKDIR /app`** – Sets `/app` as the working directory inside the container.
- **`COPY validation/ /app/validation/`** – Copies the validator source directory into the image.
- **`RUN chown -R appuser:appgroup /app`** – Assigns ownership of the application directory to the non-root user and group.
- **`USER appuser`** – Configures the container to execute the application as the non-root user.
- **`ENTRYPOINT ["python", "validation/validate_data.py"]`** – Defines the validator as the container's default executable. A CSV file path is supplied as a command-line argument when the container starts.

The Docker image contains the application code required to execute the validator. Development tools such as pytest and Ruff are not included in the runtime image.

## 3. Non-Root User Rationale

The container runs as `appuser` instead of the root user.

Running as a non-root user reduces the privileges available to the application and limits the potential impact of a vulnerability. This follows the principle of least privilege and improves container security.

However, running as a non-root user does not eliminate all container security risks, including potential container escape vulnerabilities.

## 4. Environment Configuration

The Dockerfile defines the following environment variables:

```dockerfile
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1
```

Their purposes are:

- **`PYTHONDONTWRITEBYTECODE=1`** – Prevents Python from writing `.pyc` bytecode files.
- **`PYTHONUNBUFFERED=1`** – Ensures application output is available promptly through standard output and standard error.

No application-specific environment variables are required. The validator receives the input CSV file path through its command-line argument.

## 5. Input File Mounting

The validator reads a CSV file supplied through a command-line argument.

The host's `data/input` directory is mounted inside the container at `/app/data/input`. The validator receives the container-side file path as its command-line argument.

Example run command:

```bash
docker run --rm \
  --mount type=bind,source="$(pwd)/data/input",target=/app/data/input,readonly \
  swynex-validator \
  /app/data/input/practice-data.csv
```

The input directory is mounted read-only because the validator only reads the CSV file. This prevents the container from accidentally modifying the host's input data.

## 6. Output Volume

The current validator reads the input CSV file and prints its validation results to standard output. It does not write output files.

Therefore, an output volume is unnecessary for the current implementation. A separate output volume would only be required if the application were extended to generate or modify files.

## 7. Why pytest and Ruff Are Not Installed

The runtime Docker image is intended to contain only the dependencies and files required to execute the validator.

- **pytest** is used for automated application testing.
- **Ruff** is used for Python linting and formatting checks.

These are development-time tools used during local development and CI execution. They are not required to run the validator, so they are excluded from the runtime image to keep it minimal.

## 8. Current Container Limitations

The current containerized application has the following limitations:

- The validator accepts a single CSV file path as a command-line argument.
- Batch processing and automatic directory scanning are not supported.
- Application-specific configuration through environment variables is not implemented.
- The application runs synchronously and exits after validation.
- The container's exit code follows the validator's result: `0` for successful validation and `1` for failed validation.
- The container requires the input file to be available at the path supplied through the command-line argument.

## 9. Build and Run Commands

The following commands are intended for building and running the Docker image. They are documented here for reproducibility.

**Build the Docker image:**

```bash
docker build -t swynex-validator .
```

**Run the validator using the practice dataset:**

```bash
docker run --rm \
  --mount type=bind,source="$(pwd)/data/input",target=/app/data/input,readonly \
  swynex-validator \
  /app/data/input/practice-data.csv
```

The build and runtime commands were executed during validation. Their observed results are documented in the repository README and corresponding evidence files.
