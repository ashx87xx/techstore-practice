# INC-03 отчет

TechStore, вариант 1.2, TS-12, ветка sprint-03/incident-03, 26.12.2026, время UTC

чистая копия: /home/vscode/INC-03-trusted, ID из commit.txt записал в 21:53: 794eea2abb9c6d96540cdde09cc810962badbb0a

копия сделана сценарием на этом же стенде, в /api/info вариант 1.2 TS-12

## 1. HTTP при работающей БД

| Метод и путь | До | После |
|---|---|---|
| GET /api/health | 21:53:58, 200, database connected | 21:59:12, 200, database connected |
| GET /api/tickets | 21:54:00, 200, count 3 | 21:59:14, 200, count 3 |
| GET /s3-audit/ | 21:54:02, 200, список файлов | 21:59:16, 403 |
| GET /s3-audit/sample.txt | 21:54:04, 200, текст файла | 21:59:18, 200, текст файла |

## 2. Независимая диагностика БД

| Этап | Состояние db | Health | Tickets |
|---|---|---|---|
| До, доступна | Up (healthy) | 200 connected | 200, count 3 |
| До, остановлена | Exited (0) | 200 connected | 500 |
| До, восстановлена | accepting connections | 200 connected | 200, count 3 |
| После, доступна | Up (healthy) | 200 connected | 200, count 3 |
| После, остановлена | Exited (0) | 500 | 500 |
| После, восстановлена | accepting connections | 200 connected | 200, count 3 |

## 3. Журнал

команда: docker compose logs --since 15m nginx 2>&1

до исправления есть только health (контроль) и tickets

```
[26/Dec/2026:21:53:58 +0000] "GET /api/health HTTP/1.1" 200
[26/Dec/2026:21:54:00 +0000] "GET /api/tickets HTTP/1.1" 200
```

запросов /s3-audit/ и /s3-audit/sample.txt нет, хотя оба вернули 200. при этом health в том же интервале записан, значит журнал работал, а для /s3-audit/ был отключён

после исправления записаны все четыре

```
[26/Dec/2026:21:59:12 +0000] "GET /api/health HTTP/1.1" 200
[26/Dec/2026:21:59:14 +0000] "GET /api/tickets HTTP/1.1" 200
[26/Dec/2026:21:59:16 +0000] "GET /s3-audit/ HTTP/1.1" 403
[26/Dec/2026:21:59:18 +0000] "GET /s3-audit/sample.txt HTTP/1.1" 200
```

## 4. Целостность

| Файл | До: локальный | До: исходный | После: локальный | После: исходный |
|---|---|---|---|---|
| nginx/default.conf | OK | FAILED | OK | OK |
| compose.yaml | OK | OK | OK | OK |
| app/server.mjs | OK | FAILED | OK | OK |

до исправления в локальном списке суммы default.conf и server.mjs отличались от исходного, поэтому локальный OK ничего не доказывал. после восстановления diff списков пустой

источник: /home/vscode/INC-03-trusted, коммит 794eea2abb9c6d96540cdde09cc810962badbb0a

## 5. Причины, последствия и восстановление

nginx/default.conf, location /s3-audit/

```
-        autoindex off;
-        access_log /var/log/nginx/access.log;
+        autoindex on;
+        access_log off;
```

из-за этого был виден список файлов каталога, а обращения не записывались

app/server.mjs, обработчик /api/health

```
-      await pool.query('SELECT 1');
```

из-за этого health отвечал connected при остановленной БД

изменения были в коммите учебного сценария INC-03 training state

восстановил default.conf, server.mjs и checksums.sha256 из доверенной копии. nginx -t успешно, nginx reload, node --check без ошибок, пересобрал app, ещё раз reload nginx

в конце app, db и nginx работают, заявок 3, данные сохранены. ссылка на коммит исправления в карточке
