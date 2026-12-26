# Версия и среда

TechStore, Магазин №2, вариант 1.2, TS-12

Codespaces, Ubuntu 24.04.5 LTS, ветка sprint-03/base. curl проверял в самой среде, не в контейнерах

было 8.5.0-2ubuntu10.16, кандидат и после обновления 8.5.0-2ubuntu10.17

# CVE и применимость

CVE-2026-8926: с .netrc curl мог взять пароль другого пользователя того же сайта

https://ubuntu.com/security/CVE-2026-8926

CVSS 9.1 (Critical), оценка CISA-ADP из NVD, в Ubuntu приоритет Low

моя версия 10.16 уязвима, для 24.04 исправлено в 10.17

# Обновление

сделал sudo apt update, apt-cache policy curl и симуляцию apt-get -s install --only-upgrade curl

```
4 upgraded, 0 newly installed, 0 to remove and 87 not upgraded
```

обновляются только curl и его библиотеки, ничего не удаляется. обновил через sudo apt-get install --only-upgrade curl

# Проверка работоспособности

до и после обновления app, db и nginx работают, GET /api/health отдаёт 200

```
{"status":"ok","database":"connected","service":"pm01-tickets"}
```

на ПО в контейнерах это обновление не влияет

# Контроль целостности

sha256sum -c work/sprint-03/TS-12/checksums.sha256

```
nginx/default.conf: OK
compose.yaml: OK
app/server.mjs: OK
```

опыт делал во временной папке на файлах из sprint-03/examples/integrity. доверенный список trusted.sha256 из материалов преподавателя, second.sha256 для изменённой версии

исходный файл по trusted.sha256

```
demo.txt: OK
```

diff -u

```
-limit=20
+limit=30
```

изменённый файл по trusted.sha256

```
demo.txt: FAILED
```

изменённый файл по second.sha256

```
demo.txt: OK
```

файл изменён, поэтому со старым эталоном не совпадает, а со вторым списком совпадает, потому что тот сделан уже под новую версию

одного OK по локальному списку мало, список можно пересчитать после изменения. эталон надо брать из доверенного источника и хранить отдельно. trusted.sha256 не менял
