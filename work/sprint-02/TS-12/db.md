# S2-02. Роли и привилегии PostgreSQL

Вариант: 1.2
Код: TS-12
Компания: TechStore / Магазин №2
Объект: s2_ts.inventory

## Матрица ролей

| Операция | s2_reader | s2_editor |
|---|---|---|
| SELECT | Разрешено | Разрешено |
| INSERT | Запрещено | Разрешено |
| UPDATE | Запрещено | Разрешено |
| DELETE | Запрещено | Запрещено |

## Настройка

Создал две роли без LOGIN и административных полномочий, выдал USAGE на схему s2_ts и необходимые права на таблицу

Настройка сохранена в [roles.sql](roles.sql)

## Проверка s2_reader

SET ROLE s2_reader;
SELECT * FROM s2_ts.inventory;
RESET ROLE;

SELECT вернул две записи

BEGIN;
SET LOCAL ROLE s2_reader;
INSERT INTO s2_ts.inventory (id, unit_code, sku, product) VALUES (3, 'TS-12', 'SKU-03', 'Мышь');
ROLLBACK;

BEGIN;
SET LOCAL ROLE s2_reader;
UPDATE s2_ts.inventory SET product = 'Мышь' WHERE id = 1 AND unit_code = 'TS-12';
ROLLBACK;

BEGIN;
SET LOCAL ROLE s2_reader;
DELETE FROM s2_ts.inventory WHERE id = 1 AND unit_code = 'TS-12';
ROLLBACK;

Все три операции вернули permission denied for table inventory

## Проверка s2_editor

SET ROLE s2_editor;
SELECT * FROM s2_ts.inventory;
RESET ROLE;

SELECT вернул две записи

BEGIN;
SET LOCAL ROLE s2_editor;
INSERT INTO s2_ts.inventory (id, unit_code, sku, product) VALUES (3, 'TS-12', 'SKU-03', 'Мышь');
UPDATE s2_ts.inventory SET product = 'Игровая мышь' WHERE id = 3 AND unit_code = 'TS-12';
ROLLBACK;

Результат: INSERT 0 1, UPDATE 1

BEGIN;
SET LOCAL ROLE s2_editor;
DELETE FROM s2_ts.inventory WHERE id = 1 AND unit_code = 'TS-12';
ROLLBACK;

DELETE вернул permission denied for table inventory

Все тестовые изменения отменены, исходные две записи сохранены

## Итоговая проверка

Повторное применение roles.sql прошло без ошибок

Матрица прав подтверждена:
s2_reader: t f f f
s2_editor: t t t f

API health: HTTP 200 OK, database connected
