FROM judge0/judge0:latest

# Judge0 CE Dockerfile for Render Deployment
# Uses the official Judge0 image with environment variable configuration
# The base image handles startup via its own entrypoint script

EXPOSE 2358

# Default environment variables (can be overridden at runtime on Render)
ENV JUDGE0_HEALTHCHECK_WORKERS_COUNT=1
ENV JUDGE0_MAX_WORKERS=1
ENV JUDGE0_RUN_WORKERS_COUNT=1

# Let the official image's entrypoint handle startup
