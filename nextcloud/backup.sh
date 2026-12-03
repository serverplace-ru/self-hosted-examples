#!/usr/bin/env bash
# Бэкап Nextcloud: дамп PostgreSQL и его роли, весь том /var/www/html (код, config, data, custom_apps) и копия .env.
# Запускать из каталога со стеком. Файлы кладутся в ./backup с временной меткой.
set -euo pipefail
cd "$(dirname "$0")"

COMPOSE="docker compose"
[ -f compose.https.yml ] && COMPOSE="docker compose -f compose.yml -f compose.https.yml"

STAMP=$(date +%Y%m%d-%H%M%S)
mkdir -p backup
chmod 700 backup

$COMPOSE exec -T -u www-data app php occ maintenance:mode --on
trap '$COMPOSE exec -T -u www-data app php occ maintenance:mode --off' EXIT

$COMPOSE exec -T db pg_dump -U nextcloud -d nextcloud -Fc > "backup/nextcloud-$STAMP.dump"
$COMPOSE exec -T db pg_dumpall -U nextcloud --roles-only > "backup/roles-$STAMP.sql"
$COMPOSE exec -T app tar czf - -C /var/www/html . > "backup/files-$STAMP.tar.gz"
cp .env "backup/env-$STAMP"
chmod 600 "backup/env-$STAMP" "backup/roles-$STAMP.sql"

ls -lh "backup/nextcloud-$STAMP.dump" "backup/files-$STAMP.tar.gz"
