# n8n с PostgreSQL и HTTPS через Caddy

Пример из статьи [n8n: автоматизация на своём сервере, установка через Docker Compose и бэкап](https://serverplace.ru/self-hosted/n8n/). За основу взят официальный `n8n-io/n8n-hosting` (`docker-compose/withPostgres`), изменения описаны в статье.

```bash
curl -O https://raw.githubusercontent.com/n8n-io/n8n-hosting/main/docker-compose/withPostgres/init-data.sh
chmod +x init-data.sh
cp .env.example .env
```

В `.env` замените все `change-me`: пароли создаёт `openssl rand -hex 16`, а `N8N_ENCRYPTION_KEY` создаёт `openssl rand -hex 32`. В `.env.example` стоит версия 3.4.2: статья начинает с 3.4.1, чтобы показать обновление. Ключ шифрования сохраните вне сервера: без него сохранённые учётки n8n не расшифровать.

```bash
chmod 600 .env
docker compose up -d
```

HTTPS: впишите свой домен вместо `n8n.example.com` в `Caddyfile` и `compose.https.yml`, затем

```bash
docker compose -f compose.yml -f compose.https.yml up -d
```

Проверено 2 и 3 декабря 2026 запуском (статья): n8n 3.4.1 и 3.4.2, PostgreSQL 18, Caddy 2.11.9; Docker 29.8.2 и Compose 5.5.0 на arm64, Docker 29.10.1 и Compose 5.8.1 на x86_64 (Ubuntu 24.04.5). 3 декабря файлы проверены `docker compose config` и `caddy validate`.
