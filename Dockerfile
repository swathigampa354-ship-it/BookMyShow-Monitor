# BMS Monitor: production image (dashboard + checker + Telegram bot).
# Optimized for Railway free-tier resource limits (impit TLS fingerprint HTTP, no Chromium bloat).
FROM python:3.12-slim
COPY --from=ghcr.io/astral-sh/uv:0.11 /uv /usr/local/bin/uv
WORKDIR /app
ENV UV_COMPILE_BYTECODE=1 UV_LINK_MODE=copy UV_PROJECT_ENVIRONMENT=/app/.venv
COPY pyproject.toml uv.lock README.md ./
RUN uv sync --no-dev --no-install-project
COPY app ./app
COPY static ./static
RUN uv sync --no-dev && useradd -r -u 10001 bms && mkdir -p /data && chown -R bms:bms /data
ENV HOST=0.0.0.0 PORT=8642 BMS_DATA_DIR=/data BMS_BROWSER_FALLBACK=0 PYTHONUNBUFFERED=1
EXPOSE 8642
HEALTHCHECK --interval=60s --timeout=5s CMD python -c "import os,urllib.request;urllib.request.urlopen(f'http://127.0.0.1:{os.getenv(\"PORT\",\"8642\")}/healthz',timeout=4)"
CMD ["sh", "-c", "mkdir -p \"$BMS_DATA_DIR\" && exec /app/.venv/bin/bms-monitor"]
