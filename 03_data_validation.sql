
-- 03_data_validation.sql
-- Проверка структуры и данных БД службы доставки еды.
-- Запускать после выполнения:
-- 01_create_tables.sql и 02_generate_data.sql.
-- PostgreSQL.

-- 1. Фактическое количество записей во всех 16 таблицах.

SELECT 'клиент' AS таблица, COUNT(*) AS записей FROM public.клиент
UNION ALL SELECT 'курьер', COUNT(*) FROM public.курьер
UNION ALL SELECT 'ресторан', COUNT(*) FROM public.ресторан
UNION ALL SELECT 'меню', COUNT(*) FROM public.меню
UNION ALL SELECT 'заказ', COUNT(*) FROM public."заказ"
UNION ALL SELECT 'состав_заказа', COUNT(*) FROM public.состав_заказа
UNION ALL SELECT 'история_статусов', COUNT(*) FROM public.история_статусов
UNION ALL SELECT 'история_цен', COUNT(*) FROM public.история_цен
UNION ALL SELECT 'назначение_курьера', COUNT(*) FROM public.назначение_курьера
UNION ALL SELECT 'район_доставки', COUNT(*) FROM public.район_доставки
UNION ALL SELECT 'тип_кухни', COUNT(*) FROM public.тип_кухни
UNION ALL SELECT 'категория_блюда', COUNT(*) FROM public.категория_блюда
UNION ALL SELECT 'тип_транспорта', COUNT(*) FROM public.тип_транспорта
UNION ALL SELECT 'статус_заказа', COUNT(*) FROM public.статус_заказа
UNION ALL SELECT 'единица_измерения', COUNT(*) FROM public.единица_измерения
UNION ALL SELECT 'тип_оплаты', COUNT(*) FROM public.тип_оплаты
ORDER BY таблица;

-- Ожидаемые количества для основных таблиц:
-- клиент: 1000; курьер: 100; ресторан: 20;
-- меню: 500; заказ: 5000; история_цен: 1000;
-- назначение_курьера: 5000.
-- Количество записей в составе заказа и истории статусов
-- зависит от случайной генерации.

-- 2. Проверка связей заказов с клиентами, ресторанами и статусами.
-- Все три значения должны быть равны 5000.

SELECT
    COUNT(*) AS всего_заказов,
    COUNT(р.id_ресторана) AS найдено_ресторанов,
    COUNT(к.id_клиента) AS найдено_клиентов,
    COUNT(с.id_статуса) AS найдено_статусов
FROM public."заказ" з
LEFT JOIN public.ресторан р
    ON з.id_ресторана = р.id_ресторана
LEFT JOIN public.клиент к
    ON з.id_клиента = к.id_клиента
LEFT JOIN public.статус_заказа с
    ON з.id_статуса = с.id_статуса;

-- 3. Проверка соответствия текущего статуса заказа
-- последней записи истории статусов.
-- Корректный результат: 0 несовпадений.

WITH последние_статусы AS (
    SELECT DISTINCT ON (id_заказа)
        id_заказа,
        id_статуса
    FROM public.история_статусов
    ORDER BY id_заказа, время_изменения DESC, id_истории DESC
)
SELECT COUNT(*) AS количество_несовпадений
FROM public."заказ" з
LEFT JOIN последние_статусы пс
    ON пс.id_заказа = з.id_заказа
WHERE пс.id_заказа IS NULL
   OR з.id_статуса <> пс.id_статуса;

-- 4. Проверка соответствия текущей цены блюда
-- последней записи истории цен.
-- Корректный результат: 0 несовпадений.

WITH последние_цены AS (
    SELECT DISTINCT ON (id_блюда)
        id_блюда,
        цена
    FROM public.история_цен
    ORDER BY id_блюда, дата_начала_действия DESC
)
SELECT COUNT(*) AS количество_несовпадений
FROM public.меню м
LEFT JOIN последние_цены пц
    ON пц.id_блюда = м.id_блюда
WHERE пц.id_блюда IS NULL
   OR м.цена <> пц.цена;

-- 5. Проверка наличия внешних ключей.
-- Для данной структуры ожидается 21 внешний ключ.

SELECT COUNT(*) AS количество_внешних_ключей
FROM information_schema.table_constraints
WHERE constraint_schema = 'public'
  AND constraint_type = 'FOREIGN KEY';

-- 6. Проверка наличия первичных ключей.
-- Для 16 таблиц ожидается 16 первичных ключей.

SELECT COUNT(*) AS количество_первичных_ключей
FROM information_schema.table_constraints
WHERE constraint_schema = 'public'
  AND constraint_type = 'PRIMARY KEY';

-- 7. Проверка корректности числовых значений.
-- Все значения ошибок должны быть равны 0.

SELECT 'Некорректные цены меню' AS проверка, COUNT(*) AS ошибок
FROM public.меню
WHERE цена <= 0

UNION ALL

SELECT 'Некорректное количество блюд', COUNT(*)
FROM public.состав_заказа
WHERE количество <= 0

UNION ALL

SELECT 'Некорректные цены в составе заказа', COUNT(*)
FROM public.состав_заказа
WHERE цена_на_момент_заказа <= 0

UNION ALL

SELECT 'Некорректный рейтинг курьеров', COUNT(*)
FROM public.курьер
WHERE рейтинг < 0 OR рейтинг > 5

UNION ALL

SELECT 'Некорректные цены в истории', COUNT(*)
FROM public.история_цен
WHERE цена <= 0;
