# Запуск проекта

Подробное техническое описание проекта и объяснение всех архитектурных решений
см. в [COURSEWORK_DOCUMENTATION.md](/home/dvz/gitea-local-coursework/COURSEWORK_DOCUMENTATION.md).

## Структура

```text
gitea-local-coursework/
├── COURSEWORK_DOCUMENTATION.md
├── .env.example
├── docker-compose.yml
├── README_RUN.md
├── obsidian.sh
├── start.sh
├── stop.sh
├── nginx/
│   └── default.conf
├── obsidian-sync/
│   └── sync.sh
├── obsidian-vault/
│   ├── .gitignore
│   ├── .obsidian/
│   ├── README.md
│   ├── notes/
│   │   └── first-note.md
│   └── ...
└── web/
    ├── index.html
    └── style.css
```

При первой команде `./obsidian.sh ...` внутри `obsidian-vault/` будет создана
скрытая папка `.git/`.

## Как запустить

1. Скопируй пример переменных окружения:

```bash
cp .env.example .env
```

2. Добавь локальный домен в hosts:

```bash
echo "127.0.0.1 gitea.local" | sudo tee -a /etc/hosts
```

3. Подними проект одной командой:

```bash
./start.sh
```

4. Открой стартовую страницу:

```text
http://gitea.local
```

5. Зарегистрируй пользователя через кнопку "Зарегистрироваться".

6. После входа создай пустой репозиторий `obsidian-vault`:
   не ставь галочки `README`, `.gitignore`, `License`.

7. В Gitea создай personal access token:
   `Avatar -> Settings -> Applications -> Generate New Token`.
   Достаточно прав на работу с репозиториями.

8. Заполни `OBSIDIAN_REMOTE_URL` в файле `.env` по шаблону:

```text
http://<username>:<TOKEN>@proxy/gitea/<username>/obsidian-vault.git
```

9. Открой папку `obsidian-vault/` как vault в Obsidian.

```bash
./obsidian.sh status
```

10. Дальше работай вручную командами, как в git:

```bash
./obsidian.sh status
./obsidian.sh add .
./obsidian.sh commit -m "Добавил новые заметки"
./obsidian.sh push
```

11. Если хочешь сделать все одной командой:

```bash
./obsidian.sh sync -m "Обновил vault из Obsidian"
```

12. Альтернативный вариант: после настройки прав доступа можно работать и
    напрямую обычными командами `git` в папке `obsidian-vault/`.

## Как показать функционал на защите

- Создать репозиторий: `+ -> New Repository`.
- Удалить репозиторий: `Repository Settings -> Delete this repository`.
- Добавить файл: `Add File` или `Upload Files`.
- Добавить папку через веб-интерфейс: создай файл с путем вроде `notes/topic/file.md`.
- Просмотреть файлы: открыть репозиторий и перейти по дереву файлов.
- Показать версии: вкладка `Commits` в репозитории.
- Показать связь с Obsidian: изменить любую заметку в папке `obsidian-vault/`, затем выполнить `./obsidian.sh sync -m "Обновил заметки"` и обновить страницу репозитория в Gitea.

## Полезные команды

```bash
./start.sh
./stop.sh
./obsidian.sh help
./obsidian.sh status
./obsidian.sh sync -m "Обновил заметки"
docker compose ps
```
