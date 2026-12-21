# Как установить Immich на свой сервер и заменить Google Фото

[Практикум на serverplace.ru](https://serverplace.ru/self-hosted/immich/) · [официальный релиз 4.0.0](https://github.com/immich-app/immich/releases/tag/v4.0.0)

**Проверено 21 декабря 2026:** Ubuntu 26.04.1 LTS в отдельном LXC OrbStack на ARM64, 4 CPU и 8 ГиБ памяти, Docker 29.1.3, Compose 2.40.3, PostgreSQL 14.19 и 19.0, nginx 1.28.3, Keycloak 26.4.7. Клиенты — Chrome и Immich 4.0.0 на эмуляторе Android 16.

## Новая установка

В `docker-compose.yml` из релиза изменены привязка порта и проверка обязательных переменных. Выполняйте в Bash из папки `immich` на сервере с Docker Compose. Для действующей установки сохраните прежние `.env`, пароли и пути к данным.

```bash
set -euo pipefail
umask 077
test ! -e .env
sed "s/^DB_PASSWORD=.*/DB_PASSWORD=$(openssl rand -hex 24)/" .env.example > .env
docker compose config -q
docker compose up -d --wait database redis
docker compose up -d --wait --wait-timeout 160
docker compose ps --format '{{.Name}} {{.Health}}'
curl -fsS http://127.0.0.1:2283/api/server/version
```

Для первого входа с компьютера выполните `ssh -N -L 127.0.0.1:12283:127.0.0.1:2283 user@server`, подставив свои имя и сервер. Откройте `http://127.0.0.1:12283`. Первый пользователь получает права администратора.

`nginx.conf` — локальный пример для nginx на хосте. Замените `listen`, домен и пути к сертификату и ключу на свои. С телефона нужен доступный ему HTTPS-адрес. В тесте `/.well-known/immich` вернул `{"api":{"endpoint":"/api"}}`.

## Резервная копия и миграция

Копировать нужно содержимое `library`, дамп PostgreSQL, `.env` и `docker-compose.yml`. Архивы храните отдельно от сервера. [Восстановление по инструкции Immich](https://docs.immich.app/administration/backup-and-restore) проверено в пустом каталоге: все 15 оригиналов совпали побайтово.

Для существующего PostgreSQL 14 сначала прочтите [руководство по миграции](https://immich.app/blog/v4-migration). В тесте для перехода на 19 использован `ghcr.io/immich-app/postgres:19-vectorchord1.5.0-upgrade`, а образ из примера — уже после перехода.
