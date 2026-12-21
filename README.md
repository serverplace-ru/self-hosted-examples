# self-hosted-examples

Self-hosted сервисы в Docker Compose: проверенные примеры из статей [serverplace.ru](https://serverplace.ru/self-hosted/). Каждый пример запущен перед публикацией, версии образов зафиксированы, дата проверки указана в README папки.

| Сервис | Что внутри | Статья |
|---|---|---|
| [`n8n/`](n8n/) | n8n с PostgreSQL 18 и task runner, HTTPS через Caddy | [n8n: автоматизация на своём сервере](https://serverplace.ru/self-hosted/n8n/) |
| [`nextcloud/`](nextcloud/) | Nextcloud 35 с PostgreSQL 18, Redis и cron, HTTPS через Caddy, бэкап | [Nextcloud: своё облако на VPS](https://serverplace.ru/self-hosted/nextcloud/) |
| [`postiz/`](postiz/) | Postiz с Temporal и Caddy, Telegram и отдельный Dockerfile для текстового ИИ-агента | [Postiz: автопостинг в соцсети на своём сервере](https://serverplace.ru/self-hosted/postiz/) |
| [`immich/`](immich/) | Immich 4.0.0, PostgreSQL 19, nginx и локальный порт | [Как установить Immich на свой сервер и заменить Google Фото](https://serverplace.ru/self-hosted/immich/) |

## Архитектура

### n8n

```
Интернет
   |  HTTPS :443, сертификат Let's Encrypt
   v
caddy ──────────────── только с compose.https.yml
   |  reverse_proxy n8n:5678
   v
n8n ────────────────── 127.0.0.1:5678 на хосте, том n8n_storage
   |  5679 (task broker)         |  postgres:5432
   v                             v
n8n-runner                    postgres (PostgreSQL 18), том db_storage
```

### Nextcloud

```
Интернет
   |  HTTPS :443
   v
caddy ──────────────── только с compose.https.yml
   |  reverse_proxy app:80
   v
app (Nextcloud + Apache) ── 127.0.0.1:8080 на хосте, том nextcloud
   |  postgres:5432        |  redis:6379
   v                       v
db (PostgreSQL 18)       redis (кэш и блокировки)
том db

cron ── тот же образ, /cron.sh, общий том nextcloud
```

## Как пользоваться

```bash
git clone https://github.com/serverplace-ru/self-hosted-examples.git
cd self-hosted-examples/<сервис>
cp .env.example .env   # замените все change-me
docker compose up -d
```

Файл `.env` с паролями и ключами в репозиторий не попадает (он в `.gitignore`). Подробности в README папки и в статье.

## Другие репозитории

- [docker-examples](https://github.com/serverplace-ru/docker-examples): Docker и Docker Compose.

## Лицензия

[MIT](LICENSE).
