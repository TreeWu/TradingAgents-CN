#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

ENV_FILE="${ENV_FILE:-.env.external}"
COMPOSE_FILE="${COMPOSE_FILE:-docker-compose.external.yml}"

if ! command -v docker >/dev/null 2>&1; then
  echo "docker is required"
  exit 1
fi

if ! docker compose version >/dev/null 2>&1; then
  echo "docker compose v2 is required"
  exit 1
fi

if [ ! -f "$ENV_FILE" ]; then
  cp .env.external.example "$ENV_FILE"
  echo "Created $ENV_FILE from .env.external.example"
  echo "Edit $ENV_FILE for your external MongoDB/Redis/OpenResty domain, then rerun this script."
  exit 1
fi

mkdir -p logs data

docker compose --env-file "$ENV_FILE" -f "$COMPOSE_FILE" build --pull
docker compose --env-file "$ENV_FILE" -f "$COMPOSE_FILE" up -d --remove-orphans --force-recreate
docker compose --env-file "$ENV_FILE" -f "$COMPOSE_FILE" ps

echo
echo "Deployment complete."
echo "Frontend: http://127.0.0.1:${FRONTEND_PORT:-3000}"
echo "Backend:  http://127.0.0.1:${BACKEND_PORT:-8000}"
echo "Configure OpenResty to proxy / to the frontend port and /api to the backend port."
