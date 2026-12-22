# Use official Python 3.14 slim image
FROM python:3.14-slim

# Disable Python writing .pyc files and buffer stdout/stderr
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

# Create a group and a non-root user
RUN groupadd --gid 1000 appgroup && \
    useradd --uid 1000 --gid appgroup --shell /usr/sbin/nologin --create-home appuser

# Set working directory
WORKDIR /app

# Copy only the validator source code (the script and any needed modules)
COPY validation/ /app/validation/

# Set ownership to the non-root user
RUN chown -R appuser:appgroup /app

# Switch to non-root user
USER appuser

# Define the entrypoint; the script expects a CSV file path as an argument
ENTRYPOINT ["python", "validation/validate_data.py"]
