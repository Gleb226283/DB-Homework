-- 05_performance_analysis.sql
-- Анализ производительности запроса расчёта выручки и доли ресторанов
-- в общей выручке службы доставки еды.
-- Используется EXPLAIN (ANALYZE, BUFFERS) для получения фактического
-- плана выполнения, времени выполнения и информации о доступе к данным.

EXPLAIN (ANALYZE, BUFFERS)
WITH выручка_ресторанов AS (
    SELECT
        r.id_ресторана,
        r.название_ресторана,
        COALESCE(
            SUM(sz.количество * sz.цена_на_момент_заказа),
            0
        ) AS выручка
    FROM ресторан r
    LEFT JOIN "заказ" z
        ON r.id_ресторана = z.id_ресторана
    LEFT JOIN состав_заказа sz
        ON z.id_заказа = sz.id_заказа
    GROUP BY
        r.id_ресторана,
        r.название_ресторана
)
SELECT
    название_ресторана,
    выручка,
    ROUND(
        100.0 * выручка / NULLIF(SUM(выручка) OVER (), 0),
        2
    ) AS доля_в_общей_выручке
FROM выручка_ресторанов
ORDER BY выручка DESC;

-- При проверке на тестовой базе:
-- Planning Time: 0.311 ms
-- Execution Time: 15.081 ms
-- Shared Buffers: hit=226
-- В плане выполнения использовались Seq Scan, Hash Join,
-- HashAggregate, WindowAgg и Sort.
