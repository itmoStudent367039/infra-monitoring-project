#!/usr/bin/env bash
if [[ $# != 1 || -z $1 ]]; then
    echo "Использование: $0 URL" >&2
    exit 1
fi

if ! code=$(curl -q --silent --max-time 15 --proto '=http,https' \
    --output /dev/null --write-out '%{http_code}' -- "$1"); then
    code=000
fi
if [[ $code == 200 ]]; then
    echo 'API доступен'
    exit 0
fi
echo "API недоступен, код ответа: $code"
exit 1
