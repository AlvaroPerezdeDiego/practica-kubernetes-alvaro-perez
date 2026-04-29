#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_DIR="$ROOT_DIR/app"

APP_PID=""

cleanup() {
  if [[ -n "${APP_PID}" ]] && kill -0 "${APP_PID}" 2>/dev/null; then
    kill "${APP_PID}" 2>/dev/null || true
  fi

  docker compose stop auth-db >/dev/null 2>&1 || true
}

require_command() {
  local command_name="$1"

  if ! command -v "${command_name}" >/dev/null 2>&1; then
    echo "Error: no se encontró '${command_name}' en el PATH." >&2
    exit 1
  fi
}

trap cleanup EXIT INT TERM

require_command java
echo "require_command java DONE"
require_command mvn
echo "require_command mvn DONE"
require_command npm
echo "require_command npm DONE"
require_command docker
echo "require_command docker DONE"


if ! docker compose version >/dev/null 2>&1; then
  echo "Error: no se ha encontrado 'docker compose'." >&2
  exit 1
fi

if [[ ! -d "$APP_DIR/node_modules" ]]; then
  echo "Instalando dependencias de la practica..."
  (cd "$APP_DIR" && npm install)
fi

echo "Levantando practica en http://localhost:5173 ..."
(cd "$APP_DIR" && npm run dev) &
APP_PID=$!

wait -n "$APP_PID"
