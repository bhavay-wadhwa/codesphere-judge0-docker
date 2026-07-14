FROM judge0/judge0:latest

# Judge0 CE for Render deployment
# Lightweight wrapper that exposes Judge0 API on port 2358

EXPOSE 2358

# Environment configuration (defaults, can be overridden on Render)
ENV JUDGE0_HEALTHCHECK_WORKERS_COUNT=1 \
    JUDGE0_MAX_WORKERS=1 \
    JUDGE0_RUN_WORKERS_COUNT=1 \
    POSTGRES_DB=judge0 \
    POSTGRES_USER=judge0 \
    POSTGRES_PASSWORD=judge0

# Use the official Judge0 entrypoint
# The image handles database initialization and API startup automatically
