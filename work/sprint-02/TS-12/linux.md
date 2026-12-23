S2-01. Базовая защита Linux и автоматизация администрирования

Вариант: 1.2
Код: TS-12
Компания: TechStore
Подразделение: Магазин №2

Параметры ресурса

Каталог: /opt/pm01-s2
Файл: status.txt
Содержимое: unit=TS-12
Владелец: root
Группа: s2readers
Права каталога: 750
Права файла: 640

Матрица доступа до выдачи ACL

| Пользователь | Чтение | Запись | Вход в каталог |
|---|---|---|---|
| Оператор | Разрешено | Запрещено | Разрешено |
| Гость | Запрещено | Запрещено | Запрещено |

Настройка пользователей и ресурса

sudo groupadd s2readers
sudo useradd -m -s /bin/bash s2operator
sudo useradd -m -s /bin/bash s2guest
sudo usermod -aG s2readers s2operator
sudo mkdir -p /opt/pm01-s2
printf 'unit=TS-12\n' | sudo tee /opt/pm01-s2/status.txt
sudo chown root:s2readers /opt/pm01-s2 /opt/pm01-s2/status.txt
sudo chmod 750 /opt/pm01-s2
sudo chmod 640 /opt/pm01-s2/status.txt

Проверил группу и пользователей командами getent group s2readers, id s2operator и id s2guest

Оператор входит в группу s2readers, гость не входит

Проверка прав

ls -ld /opt/pm01-s2
Результат: drwxr-x--- root s2readers

sudo ls -l /opt/pm01-s2/status.txt
Результат: -rw-r----- root s2readers

При использовании sudo -u система запросила пароль, поэтому использовал runuser без изменения правил sudo

sudo runuser -u s2operator -- cat /opt/pm01-s2/status.txt
Результат: unit=TS-12

sudo runuser -u s2operator -- test -w /opt/pm01-s2/status.txt
echo $?
Результат: 1

sudo runuser -u s2guest -- cat /opt/pm01-s2/status.txt
Результат: Permission denied

sudo runuser -u s2guest -- test -w /opt/pm01-s2/status.txt
echo $?
Результат: 1

Результаты соответствуют матрице доступа, проход оператора подтверждён чтением, запрет прохода гостя следует из прав каталога

Выдача ACL

Установил отсутствующий пакет acl

sudo apt-get update
sudo apt-get install -y acl

sudo setfacl -m u:s2guest:x /opt/pm01-s2
sudo setfacl -m u:s2guest:r /opt/pm01-s2/status.txt

sudo getfacl /opt/pm01-s2 /opt/pm01-s2/status.txt

ACL каталога: user:s2guest:--x
ACL файла: user:s2guest:r--

sudo runuser -u s2guest -- cat /opt/pm01-s2/status.txt
Результат: unit=TS-12

Матрица доступа после выдачи ACL

| Пользователь | Чтение | Запись | Вход в каталог |
|---|---|---|---|
| Оператор | Разрешено | Запрещено | Разрешено |
| Гость | Разрешено | Запрещено | Разрешено |

Отзыв ACL

sudo setfacl -x u:s2guest /opt/pm01-s2
sudo setfacl -x u:s2guest /opt/pm01-s2/status.txt

sudo getfacl /opt/pm01-s2 /opt/pm01-s2/status.txt

Записи s2guest отсутствуют

sudo runuser -u s2guest -- cat /opt/pm01-s2/status.txt
Результат: Permission denied

sudo runuser -u s2operator -- cat /opt/pm01-s2/status.txt
Результат: unit=TS-12

Доступ гостя отозван, доступ оператора сохранён

Матрица доступа после отзыва ACL

| Пользователь | Чтение | Запись | Вход в каталог |
|---|---|---|---|
| Оператор | Разрешено | Запрещено | Разрешено |
| Гость | Запрещено | Запрещено | Запрещено |

Проверка скрипта

bash -n work/sprint-02/TS-12/check-service.sh

Ошибок синтаксиса нет

bash work/sprint-02/TS-12/check-service.sh
Сервис доступен: HTTP 200
echo $?
0

bash work/sprint-02/TS-12/check-service.sh http://127.0.0.1:8080/does-not-exist
Ошибка: HTTP 404
echo $?
1

Оба запуска выполнены успешно, обработка отсутствия HTTP-ответа предусмотрена в скрипте
