# self-hosted-examples

Self-hosted сервисы в Docker Compose: проверенные примеры из статей [serverplace.ru](https://serverplace.ru/self-hosted/). Каждый пример запущен перед публикацией, версии образов зафиксированы, дата проверки указана в README папки.

| Сервис | Что внутри | Статья |
|---|---|---|
| [`n8n/`](n8n/) | n8n с PostgreSQL 18 и task runner, HTTPS через Caddy | [n8n на своём сервере](https://serverplace.ru/self-hosted/n8n/) |

## Архитектура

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
