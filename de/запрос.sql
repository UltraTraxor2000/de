-- 1. Рассчитываем стоимость материалов для одного изделия
WITH material_cost AS (
    SELECT
        s.product_code,
        SUM(s.quantity * m.price) AS material_cost
    FROM public.specifications s
    JOIN public.materials m
        ON m.code = s.material_code
    GROUP BY s.product_code
),

-- 2. Рассчитываем стоимость операций для одного изделия
operation_cost AS (
    SELECT
        po.product_code,
        SUM(po.quantity * op.price) AS operation_cost
    FROM public.product_operations po
    JOIN public.operations op
        ON op.code = po.operation_code
    GROUP BY po.product_code
),

-- 3. Получаем полную производственную стоимость изделия
product_cost AS (
    SELECT
        p.code AS product_code,
        COALESCE(mc.material_cost, 0)
        + COALESCE(oc.operation_cost, 0) AS total_cost
    FROM public.products p
    LEFT JOIN material_cost mc
        ON mc.product_code = p.code
    LEFT JOIN operation_cost oc
        ON oc.product_code = p.code
),

-- 4. Рассчитываем суммы по каждому заказу
order_totals AS (
    SELECT
        o.order_number,
        COALESCE(
            SUM(oi.quantity * oi.price), 0
        ) AS sales_amount,
        COALESCE(
            SUM(oi.quantity * COALESCE(pc.total_cost, 0)), 0
        ) AS production_cost
    FROM public.orders o
    LEFT JOIN public.order_items oi
        ON oi.order_number = o.order_number
    LEFT JOIN product_cost pc
        ON pc.product_code = oi.product_code
    GROUP BY o.order_number
)

-- 5. Выводим итоговую таблицу
SELECT
    o.order_number AS "Номер заказа",
    o.order_date AS "Дата заказа",
    c.name AS "Заказчик",
    ROUND(ot.sales_amount, 2) AS "Сумма продажи",
    ROUND(ot.production_cost, 2) AS "Производственная стоимость"
FROM public.orders o
JOIN public.customers c
    ON c.id = o.customer_id
JOIN order_totals ot
    ON ot.order_number = o.order_number
ORDER BY o.order_number;