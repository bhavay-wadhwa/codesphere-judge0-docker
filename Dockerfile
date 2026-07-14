FROM judge0/judge0:latest

# Judge0 CE Dockerfile for Render Deployment
# This is a lightweight wrapper around the official Judge0 image
# For production, ensure sufficient memory allocation (minimum 2GB recommended)

EXPOSE 2358

# Default environment variables can be overridden at runtime
ENV JUDGE0_HEALTHCHECK_WORKERS_COUNT=1
ENV JUDGE0_MAX_WORKERS=1
ENV JUDGE0_RUN_WORKERS_COUNT=1

# Start Judge0
CMD ["gunicorn", "--bind", "0.0.0.0:2358", "--workers", "1", "--timeout", "600", "app:app"]
