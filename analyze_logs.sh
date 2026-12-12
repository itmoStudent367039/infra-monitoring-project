#!/usr/bin/env bash
set -euo pipefail

# Публикуем только полностью сформированный тестовый журнал.
log=$(mktemp ./access.log.XXXXXX)
trap 'rm -f "$log"' EXIT
awk 'BEGIN {
    for (i = 0; i < 300; i++) {
        ip = i < 120 ? 10 : i < 210 ? 11 : i < 270 ? 12 : 13
        n = i % 30
        code = i < 240 ? 200 : i < 265 ? 401 : i < 280 ? 404 : i < 292 ? 500 : 503
        request = (code == 401 || n % 2) ? "POST /api/login" : "GET /api/users"
        printf "192.168.1.%d - - [15/Aug/2026:10:%02d:%02d] \"%s HTTP/1.1\" %d\n", ip, 15+int(i/60), i%60, request, code
    }
}' > "$log"
mv -f "$log" access.log

awk '$NF ~ /^4[0-9][0-9]$/ {client++}
     $NF ~ /^5[0-9][0-9]$/ {server++}
     END {printf "Всего запросов: %d\nОшибки 4xx: %d\nОшибки 5xx: %d\n", NR, client, server}' access.log
echo 'Топ-3 IP по числу запросов:'
grep -Eo '^([0-9]{1,3}\.){3}[0-9]{1,3} ' access.log |
    sed 's/ $//' | sort | uniq -c | sort -rn |
    awk 'NR <= 3 {printf "%s — %d\n", $2, $1}'
