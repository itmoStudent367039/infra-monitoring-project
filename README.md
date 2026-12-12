# Мониторинг HTTP API

[Открыть реализацию и инструкции в ветке feature/monitoring](https://github.com/itmoStudent367039/infra-monitoring-project/tree/feature/monitoring)

Проект проверяет доступность API, анализирует журнал запросов и запускает echo-сервис за nginx.

[Анализ HTTP и дамп](docs/traffic-analysis.md)

## Проверка API

Для запуска нужны Bash 3.2 или новее, curl, awk, grep, sed, sort, uniq и mktemp. Команды выполняются из корня проекта.

```bash
./check_api.sh https://httpbin.org/status/200
echo $?
./check_api.sh http://
echo $?
```

Только HTTP 200 даёт «API доступен» и код выхода 0. При другом статусе скрипт печатает его и возвращает 1. Значение 000 означает ошибку curl, например неверный URL или превышение 15 секунд. Скрипт ожидает один непустой аргумент и не следует редиректам.

## Анализ тестовых запросов

```bash
./analyze_logs.sh
```

Каждый запуск **заменяет access.log в текущем каталоге** тестовыми данными. Не запускайте скрипт рядом с рабочим журналом. Для 300 запросов ожидаются 40 ошибок 4xx и 20 ошибок 5xx. Три наиболее частых адреса 192.168.1.10, .11 и .12 встречаются 120, 90 и 60 раз.

## Локальный стенд

Установите Docker с Compose v2 и освободите порт 80. Для первой загрузки образов нужен доступ к Docker Hub. Если отдельной команды docker-compose нет, используйте docker compose.

```bash
docker compose config --quiet
docker-compose up -d
docker compose exec -T proxy nginx -t
docker-compose ps
curl http://localhost:80
./check_api.sh http://localhost:80
docker compose down
```

Запрос проходит через nginx на 127.0.0.1:80 к api:8080 по внутренней сети monitoring. Ожидается HTTP 200 и текст `Monitoring Service Active`. Порт API на хосте не публикуется.

## Проверки PR

При открытии, повторном открытии и обновлении PR GitHub Actions проверяет синтаксис, ошибки аргументов, недопустимый URL и сводку журнала во временном каталоге. Последний шаг требует доступа к httpbin.org и завершается успешно только при HTTP 200.

```bash
bash -n check_api.sh
bash -n analyze_logs.sh
bash tests/test.sh
./check_api.sh https://httpbin.org/status/200
```

## Перенос проекта по SSH и SCP

Нужны OpenSSH, tar и доступ к серверу. Замените учебный адрес и пользователя. Создайте отдельный ключ с парольной фразой, если такого ключа ещё нет. Сверьте отпечаток сервера с администратором перед первым подключением. На сервер копируется только открытая часть ключа.

```bash
ssh-keygen -t ed25519 -f ~/.ssh/monitoring
ssh-copy-id -i ~/.ssh/monitoring.pub deploy@example.org
```

Соберите архив из корня проекта и проверьте список файлов. В него входят только скрипты, конфигурация и инструкция.

```bash
tar -czf /tmp/infra-monitoring.tar.gz README.md check_api.sh analyze_logs.sh docker-compose.yml nginx/default.conf tests/test.sh
tar -tf /tmp/infra-monitoring.tar.gz
```

Передайте архив по SCP и разверните его в новом каталоге на сервере с Docker Compose. Проверьте ответ локально на сервере через SSH.

```bash
scp -i ~/.ssh/monitoring /tmp/infra-monitoring.tar.gz deploy@example.org:~/
ssh -i ~/.ssh/monitoring deploy@example.org 'mkdir monitoring && cd monitoring && tar -xzf ../infra-monitoring.tar.gz && docker compose up -d'
ssh -i ~/.ssh/monitoring deploy@example.org 'curl http://localhost:80'
```
