# S4-01. Резервное копирование

TechStore, Магазин №2, вариант 1.2, TS-12, ветка sprint-04/base

## 1. Стенд и контрольная заявка

работают app, db (healthy) и nginx

info и health

```
{"company":"TechStore","variant":"1.2","unit_code":"TS-12","unit_name":"Магазин №2"}
{"status":"ok","database":"connected","service":"pm01-tickets"}
```

контрольная заявка совпадает в GET /api/tickets и SQL: id 7, unit_code TS-12, title Backup test TS-12, status open

## 2. Время UTC и состав копий

начало 2026-12-26 21:21:14 UTC, папка вне Git /home/vscode/pm04.BPpsFr

дамп labdb.dump, 5.7K, код выхода pg_dump 0

в config.tar.gz лежат compose.yaml и nginx/default.conf

## 3. Проверка содержимого

```
3464; 0 16386 TABLE DATA public tickets labuser
```

перечень tar

```
compose.yaml
nginx/default.conf
```

оба извлечённых файла совпали с исходными, diff вернул 0

## 4. SHA-256 и вывод

```
labdb.dump: OK
config.tar.gz: OK
```

суммы показывают, что файлы не изменились после их подсчёта. восстановятся ли данные и заявка 7, можно узнать только после пробного восстановления

## 5. Пробное восстановление

создал отдельную базу labdb_test и восстановил в неё labdb.dump через pg_restore, рабочую базу labdb не трогал

проверил контрольную заявку в labdb_test

```
 id | unit_code |       title       | status
----+-----------+-------------------+--------
  7 | TS-12     | Backup test TS-12 | open
```

заявка 7 восстановилась, id, unit_code, title и status совпали с исходными. значит, данные из копии можно вернуть
