#!/bin/sh
set -eu

PROJECT_DIR="$(CDPATH= cd -- "$(dirname "$0")" && pwd)"

if ! getent hosts gitea.local >/dev/null 2>&1; then
  echo "Предупреждение: домен gitea.local не найден в /etc/hosts"
  echo "Добавь строку: 127.0.0.1 gitea.local"
fi

cd "$PROJECT_DIR"
docker compose up -d --remove-orphans

echo
echo "Проект запущен"
echo "Стартовая страница: http://gitea.local"
echo "Gitea: http://gitea.local/gitea/"
echo "Obsidian-команды: ./obsidian.sh help"
