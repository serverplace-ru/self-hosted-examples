# Postiz: автопостинг в соцсети на своём сервере через Docker Compose

[Практикум на serverplace.ru](https://serverplace.ru/self-hosted/postiz/) · [Исходники примера на GitHub](https://github.com/serverplace-ru/self-hosted-examples/tree/main/postiz)

Проверено 16 декабря 2026: Postiz 2.26.4, Docker 29.8.2, Compose 5.5.0, linux/arm64. В примере локальный вход, отдельные базы PostgreSQL для Postiz и Temporal и HTTPS через Caddy. Порт 18443 опубликован только на loopback хоста.

1. Распакуйте файлы в пустую папку. Создайте `.env` по `.env.example` с правами `600`. Для каждого из `PG_PASSWORD`, `TEMP_PASSWORD` и `JWT_SECRET` отдельно выполните `openssl rand -hex 32`, для `ENCRYPTION_KEY` — `openssl rand -base64 32`.
2. Запустите `docker compose config -q` и `docker compose up -d --wait --wait-timeout 420`.
3. Скопируйте открытый сертификат командой `docker compose cp caddy:/data/caddy/pki/authorities/local/root.crt ./root.crt`. Проверьте `curl --cacert root.crt --resolve postiz.localhost:18443:127.0.0.1 https://postiz.localhost:18443/api/auth/can-register`. На чистой базе ответ `{"register":true}`. Первую учётную запись создайте до предоставления доступа остальным пользователям.
4. Доверие к этому локальному центру в браузере нужно настроить отдельно. При замене его своим HTTPS меняются внешний URL и маршрут к `postiz:5000`. Параметры Pocket ID задаются в окружении приложения по примеру из статьи.

Данные лежат в `state/`. `.env`, ключ центра Caddy и базы с токенами приватны. Полную файловую копию делайте при остановленном стеке; для пробного восстановления используйте другой пустой каталог и отдельное имя проекта. Копии с рабочими токенами нельзя давать доступ к площадкам одновременно с оригиналом.

## Необязательно: свой шлюз для текстового агента

В закрытом `.env` задайте `OPENAI_BASE_URL` (адрес шлюза с `/v1`), `OPENAI_API_KEY` и `POSTIZ_AGENT_MODEL`. Шлюз должен поддерживать Chat Completions, потоковые ответы и вызовы инструментов. В Postiz 2.26.4 выбор модели встроенного агента зафиксирован в коде; `agent-image/Dockerfile` проверяет ожидаемые строки и меняет только выбор модели текстового чата и его адаптера. Ключ в сборку не передаётся.

```bash
docker compose -f compose.yml -f compose.agent.yml build postiz
docker compose -f compose.yml -f compose.agent.yml up -d --no-deps --wait postiz
```

Для следующих запусков передавайте оба Compose-файла. Дополните резервную копию файлами `compose.agent.yml` и `agent-image/Dockerfile`. Для возврата к официальному образу выполните `docker compose -f compose.yml up -d --no-deps --wait postiz`.
