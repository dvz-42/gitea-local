#!/bin/sh
set -eu

PROJECT_DIR="$(CDPATH= cd -- "$(dirname "$0")" && pwd)"

cd "$PROJECT_DIR"

# Удаляем legacy-контейнер старой автосинхронизации, если он остался после обновления.
if docker ps -a --format '{{.Names}}' | grep -qx 'obsidian-sync'; then
  docker rm -f obsidian-sync >/dev/null 2>&1 || true
fi

docker compose down --remove-orphans

echo
echo "Проект остановлен"
