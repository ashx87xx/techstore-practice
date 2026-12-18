#!/usr/bin/env bash

url="${1:-http://127.0.0.1:8080/api/health}"

if ! status=$(curl -sS -o /dev/null -w '%{http_code}' --max-time 5 "$url"); then
    echo "Ошибка: HTTP-ответ не получен" >&2
    exit 1
fi

if [ "$status" = "200" ]; then
    echo "Сервис доступен: HTTP $status"
    exit 0
else
    echo "Ошибка: HTTP $status" >&2
    exit 1
fi
