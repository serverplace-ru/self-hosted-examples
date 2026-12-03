# Nextcloud с PostgreSQL, Redis, cron и HTTPS через Caddy

Пример из статьи [Nextcloud: своё облако на VPS, установка через Docker Compose, HTTPS и бэкап](https://serverplace.ru/self-hosted/nextcloud/). Образ `nextcloud:<версия>-apache` с автонастройкой через переменные окружения, PostgreSQL 18, Redis с паролем, отдельный контейнер cron и бэкап-скрипт.

Файлы:

- `compose.yml`: база, Redis, приложение, cron (порт только на `127.0.0.1:8080`);
- `compose.https.yml`: добавка с Caddy, заголовком HSTS и настройками за прокси;
- `Caddyfile` боевой, `Caddyfile.test` с `tls internal` для проверки без домена;
- `hsts.conf`: заголовок HSTS внутри Apache (проверка Nextcloud ходит мимо Caddy);
- `backup.sh`: дамп базы, роли PostgreSQL, том с файлами, копия `.env`.

Запуск:

```bash
cp .env.example .env
```

В `.env` замените все `change-me`, пароли создаёт `openssl rand -hex 16`. В `.env.example` стоит версия 35.0.3: статья начинает с 35.0.2, чтобы показать обновление. В `NEXTCLOUD_TRUSTED_DOMAINS` перечислите через пробел все адреса, по которым будете открывать Nextcloud: список читается только при первой установке.

```bash
chmod 600 .env
docker compose up -d
```

HTTPS: укажите домен в `NEXTCLOUD_DOMAIN` (DNS-запись должна вести на сервер, порты 80 и 443 открыты), затем

```bash
docker compose -f compose.yml -f compose.https.yml up -d
```

Бэкап: `./backup.sh`. Порядок восстановления и обновления описан в статье.

Проверено 3 декабря 2026 запуском (статья): Nextcloud 35.0.2 и 35.0.3, PostgreSQL 18.7, Redis 8.12.0, Caddy 2.11.9, Docker 29.10.1, Docker Compose 5.8.1, Ubuntu 24.04.5 на arm64 и x86_64. HTTPS проверен с `Caddyfile.test`: в нём внутренний сертификат Caddy (`tls internal`) вместо публичного.
