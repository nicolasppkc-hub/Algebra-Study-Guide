#!/usr/bin/env bash
# One-time setup for the local n8n stack. Run:  bash setup.sh
set -euo pipefail

cd "$(dirname "$0")"

if ! command -v docker >/dev/null 2>&1; then
  echo "Docker is not installed. Get Docker Desktop: https://www.docker.com/products/docker-desktop/"
  exit 1
fi

if ! docker compose version >/dev/null 2>&1; then
  echo "'docker compose' is unavailable. Update Docker Desktop, or install the compose plugin."
  exit 1
fi

if [ ! -f .env ]; then
  cp .env.example .env
  if command -v openssl >/dev/null 2>&1; then
    key=$(openssl rand -hex 32)
  else
    key=$(head -c 32 /dev/urandom | od -An -tx1 | tr -d ' \n')
  fi
  # Portable in-place edit (BSD sed on macOS needs the empty backup arg).
  sed -i.bak "s|^N8N_ENCRYPTION_KEY=.*|N8N_ENCRYPTION_KEY=${key}|" .env && rm -f .env.bak
  echo "Created .env with a fresh encryption key. Back this file up."
else
  echo ".env already exists — leaving it alone."
fi

docker compose up -d
echo
echo "n8n is starting. Open http://localhost:5678 and create your owner account."
echo "Logs:  docker compose logs -f n8n"
