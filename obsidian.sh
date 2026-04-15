#!/bin/sh
set -eu

PROJECT_DIR="$(CDPATH= cd -- "$(dirname "$0")" && pwd)"
COMMAND="${1:-help}"

requires_running_services() {
  case "$1" in
    pull|push|sync)
      return 0
      ;;
    *)
      return 1
      ;;
  esac
}

ensure_gitea_is_running() {
  RUNNING_SERVICES="$(docker compose ps --services --status running)"

  echo "$RUNNING_SERVICES" | grep -qx 'gitea' || {
    echo "Сначала запусти проект командой ./start.sh" >&2
    exit 1
  }

  echo "$RUNNING_SERVICES" | grep -qx 'proxy' || {
    echo "Сначала запусти проект командой ./start.sh" >&2
    exit 1
  }
}

cd "$PROJECT_DIR"

if requires_running_services "$COMMAND"; then
  ensure_gitea_is_running
fi

docker compose --profile obsidian-cli run --rm --no-deps obsidian-sync "$@"
