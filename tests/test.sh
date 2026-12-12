#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cd "$work"

expect_error() {
    local rc=0
    "$root/check_api.sh" "$@" >result 2>&1 || rc=$?
    [[ $rc == 1 ]]
}
expect_error
grep -q 'Использование' result
expect_error ''
expect_error a b
expect_error http://
grep -Fx 'API недоступен, код ответа: 000' result

"$root/analyze_logs.sh" >summary
[[ $(wc -l < access.log) -eq 300 ]]
cat >expected <<'END'
Всего запросов: 300
Ошибки 4xx: 40
Ошибки 5xx: 20
Топ-3 IP по числу запросов:
192.168.1.10 — 120
192.168.1.11 — 90
192.168.1.12 — 60
END
diff -u expected summary
