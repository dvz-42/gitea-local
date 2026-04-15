#!/bin/sh
set -eu

VAULT_DIR="${VAULT_DIR:-/vault}"
GIT_NAME="${GIT_NAME:-Obsidian Sync Bot}"
GIT_EMAIL="${GIT_EMAIL:-obsidian-bot@gitea.local}"
REMOTE_URL="${REMOTE_URL:-}"
REMOTE_NAME="${REMOTE_NAME:-sync}"
BRANCH="${BRANCH:-main}"

log() {
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*"
}

redact_url() {
  case "$1" in
    http://*|https://*)
      printf '%s\n' "$1" | sed -E 's#(https?://)[^@]+@#\1<redacted>@#'
      ;;
    "")
      printf '<empty>\n'
      ;;
    *)
      printf '<invalid-remote-url>\n'
      ;;
  esac
}

fail() {
  echo "Ошибка: $*" >&2
  exit 1
}

usage() {
  cat <<'EOF'
Использование:
  ./obsidian.sh status
  ./obsidian.sh add <file-or-path>
  ./obsidian.sh commit -m "Сообщение"
  ./obsidian.sh pull
  ./obsidian.sh push
  ./obsidian.sh sync -m "Сообщение"
  ./obsidian.sh log

Команды:
  status    Показать состояние git-репозитория vault
  add       Добавить файлы в staging
  commit    Создать коммит вручную
  pull      Забрать изменения из Gitea
  push      Отправить изменения в Gitea
  sync      Выполнить add -A, commit, pull --rebase и push
  log       Показать историю коммитов
  remote    Показать настроенный remote
  help      Показать эту справку
EOF
}

active_remote_name() {
  if [ -n "$REMOTE_URL" ] && git remote | grep -q "^${REMOTE_NAME}$"; then
    printf '%s\n' "$REMOTE_NAME"
    return 0
  fi

  if git remote | grep -q '^origin$'; then
    printf 'origin\n'
    return 0
  fi

  return 1
}

active_branch_name() {
  CURRENT_BRANCH="$(git branch --show-current 2>/dev/null || true)"

  if [ -n "$CURRENT_BRANCH" ]; then
    printf '%s\n' "$CURRENT_BRANCH"
    return 0
  fi

  printf '%s\n' "$BRANCH"
}

ensure_repository() {
  if [ ! -d "$VAULT_DIR" ]; then
    log "Папка vault не найдена: $VAULT_DIR"
    exit 1
  fi

  cd "$VAULT_DIR"

  git config --global --add safe.directory "$VAULT_DIR"

  if [ ! -d ".git" ]; then
    log "Git-репозиторий не найден, выполняю инициализацию"
    git init --initial-branch "$BRANCH" >/dev/null 2>&1
  fi

  git config user.name "$GIT_NAME"
  git config user.email "$GIT_EMAIL"
  git config pull.rebase true
  git config rebase.autoStash true
}

ensure_remote() {
  if [ -z "$REMOTE_URL" ]; then
    return 0
  fi

  case "$REMOTE_URL" in
    http://*|https://*)
      ;;
    *)
      fail "OBSIDIAN_REMOTE_URL должен содержать полный URL репозитория, а не только токен."
      ;;
  esac

  if git remote | grep -q "^${REMOTE_NAME}$"; then
    git remote set-url "$REMOTE_NAME" "$REMOTE_URL" >/dev/null 2>&1 || true
  else
    git remote add "$REMOTE_NAME" "$REMOTE_URL" >/dev/null 2>&1 || true
  fi
}

require_remote() {
  if ! CURRENT_REMOTE="$(active_remote_name)"; then
    fail "удаленный репозиторий не настроен. Заполни OBSIDIAN_REMOTE_URL в .env."
  fi

  if ! git ls-remote "$CURRENT_REMOTE" >/dev/null 2>&1; then
    fail "удаленный репозиторий недоступен. Проверь OBSIDIAN_REMOTE_URL и существование репозитория."
  fi
}

run_status() {
  git status "$@"
}

run_add() {
  [ "$#" -gt 0 ] || fail "укажи файл, папку или '.' для команды add."
  git add "$@"
}

run_commit() {
  [ "$#" -gt 0 ] || fail "для commit передай аргументы, например: commit -m \"Обновил заметки\""
  git commit "$@"
}

run_pull() {
  require_remote
  TARGET_BRANCH="$(active_branch_name)"

  if [ -n "$(git ls-remote --heads "$CURRENT_REMOTE" "$TARGET_BRANCH" 2>/dev/null || true)" ]; then
    git pull --rebase "$CURRENT_REMOTE" "$TARGET_BRANCH"
  else
    log "В удаленном репозитории пока нет ветки $TARGET_BRANCH"
  fi
}

run_push() {
  require_remote
  TARGET_BRANCH="$(active_branch_name)"
  git push -u "$CURRENT_REMOTE" "$TARGET_BRANCH"
}

run_log() {
  git log --oneline --decorate --graph -n "${1:-10}"
}

run_remote() {
  if CURRENT_REMOTE="$(active_remote_name 2>/dev/null)"; then
    echo "$CURRENT_REMOTE -> $(redact_url "$(git remote get-url "$CURRENT_REMOTE")")"
  else
    fail "remote пока не настроен. Заполни OBSIDIAN_REMOTE_URL в .env."
  fi
}

run_sync() {
  COMMIT_MESSAGE=""

  while [ "$#" -gt 0 ]; do
    case "$1" in
      -m|--message)
        shift
        [ "$#" -gt 0 ] || fail "после -m нужно указать сообщение коммита."
        COMMIT_MESSAGE="$1"
        ;;
      *)
        fail "неизвестный аргумент для sync: $1"
        ;;
    esac
    shift
  done

  if [ -z "$COMMIT_MESSAGE" ]; then
    COMMIT_MESSAGE="obsidian update $(date '+%Y-%m-%d %H:%M:%S')"
  fi

  git add -A

  if git diff --cached --quiet; then
    log "Локальных изменений для коммита нет"
  else
    git commit -m "$COMMIT_MESSAGE"
  fi

  run_pull
  run_push
}

ensure_repository
ensure_remote

COMMAND="${1:-help}"

if [ "$#" -gt 0 ]; then
  shift
fi

case "$COMMAND" in
  status)
    run_status "$@"
    ;;
  add)
    run_add "$@"
    ;;
  commit)
    run_commit "$@"
    ;;
  pull)
    run_pull "$@"
    ;;
  push)
    run_push "$@"
    ;;
  sync)
    run_sync "$@"
    ;;
  log)
    run_log "$@"
    ;;
  remote)
    run_remote "$@"
    ;;
  help|-h|--help)
    usage
    ;;
  *)
    fail "неизвестная команда: $COMMAND"
    ;;
esac
