/* ПРАКТИЧЕСКАЯ РАБОТА 2: Анализ данных аптеки
   ПОЛНЫЙ СПИСОК: 30 ЗАПРОСОВ
*/

SET search_path TO public;

-- ==========================================
-- БЛОК 1: Простые SELECT с WHERE (5 шт)
-- ==========================================

-- 1. Лекарства дороже 3000
SELECT * FROM "medicines" WHERE price > 3000;

-- 2. Продажи филиала №1
SELECT * FROM "sales" WHERE branch_id = 1;

-- 3. Продажи, где куплено более 3 единиц
SELECT * FROM "sales" WHERE quantity > 3;

-- 4. Все категории, кроме 'Vitamins'
SELECT * FROM "categories" WHERE name <> 'Vitamins';

-- 5. Лекарства на букву 'A'
SELECT * FROM "medicines" WHERE name LIKE 'A%';


-- ==========================================
-- БЛОК 2: Агрегации GROUP BY с HAVING (5 шт)
-- ==========================================

-- 6. Выручка по филиалам
SELECT branch_id, SUM(total_amount) as revenue FROM "sales" GROUP BY branch_id;

-- 7. Средняя цена в каждой категории
SELECT category_id, AVG(price) as avg_p FROM "medicines" GROUP BY category_id;

-- 8. Категории с выручкой более 30,000
SELECT m.category_id, SUM(s.total_amount)
FROM "sales" s JOIN "medicines" m ON s.medicine_id = m.id
GROUP BY m.category_id HAVING SUM(s.total_amount) > 30000;

-- 9. Филиалы, где было больше 100 чеков
SELECT branch_id, COUNT(*) FROM "sales" GROUP BY branch_id HAVING COUNT(*) > 100;

-- 10. Популярные товары (продано более чем на 10,000 суммарно)
SELECT medicine_id, SUM(total_amount) FROM "sales" GROUP BY medicine_id HAVING SUM(total_amount) > 10000;


-- ==========================================
-- БЛОК 3: JOIN (10 шт)
-- ==========================================

-- 11. Лекарства + Категории
SELECT m.name, c.name as category FROM "medicines" m JOIN "categories" c ON m.category_id = c.id;

-- 12. Лог продаж с названиями
SELECT s.sale_date, m.name, s.total_amount FROM "sales" s JOIN "medicines" m ON s.medicine_id = m.id;

-- 13. Выручка по именам категорий
SELECT c.name, SUM(s.total_amount) FROM "sales" s
JOIN "medicines" m ON s.medicine_id = m.id JOIN "categories" c ON m.category_id = c.id GROUP BY c.name;

-- 14. Продажи категории 'Antibiotics'
SELECT s.* FROM "sales" s JOIN "medicines" m ON s.medicine_id = m.id
JOIN "categories" c ON m.category_id = c.id WHERE c.name = 'Antibiotics';

-- 15. Товары без продаж (LEFT JOIN)
SELECT m.name FROM "medicines" m LEFT JOIN "sales" s ON m.id = s.medicine_id WHERE s.medicine_id IS NULL;

-- 16. Средний чек по названию категории
SELECT c.name, AVG(s.total_amount) FROM "sales" s
JOIN "medicines" m ON s.medicine_id = m.id JOIN "categories" c ON m.category_id = c.id GROUP BY c.name;

-- 17. Топ-3 дорогих проданных лекарства
SELECT DISTINCT m.name, m.price FROM "sales" s JOIN "medicines" m ON s.medicine_id = m.id ORDER BY m.price DESC LIMIT 3;

-- 18. Количество разных товаров в каждом филиале
SELECT branch_id, COUNT(DISTINCT medicine_id) FROM "sales" GROUP BY branch_id;

-- 19. Прибыль с каждой позиции (Цена - Себестоимость)
SELECT m.name, (s.total_amount - (m.cost_price * s.quantity)) as profit FROM "sales" s JOIN "medicines" m ON s.medicine_id = m.id;

-- 20. Количество проданных упаковок по каждому названию
SELECT m.name, SUM(s.quantity) FROM "medicines" m JOIN "sales" s ON m.id = s.medicine_id GROUP BY m.name;


-- ==========================================
-- БЛОК 4: Оконные функции (5 шт)
-- ==========================================

-- 21. Ранг цен внутри категорий
SELECT name, category_id, price, RANK() OVER(PARTITION BY category_id ORDER BY price DESC) FROM "medicines";

-- 22. Накопительная выручка (Running Total)
SELECT sale_date, total_amount, SUM(total_amount) OVER(ORDER BY sale_date) as running_total FROM "sales";

-- 23. Доля каждой продажи в выручке дня (%)
SELECT sale_date, total_amount, (total_amount / SUM(total_amount) OVER(PARTITION BY sale_date) * 100) as day_share FROM "sales";

-- 24. Разница в сумме с предыдущей продажей (LAG)
SELECT medicine_id, total_amount, total_amount - LAG(total_amount) OVER(ORDER BY sale_date) as diff FROM "sales";

-- 25. Средняя цена категории в каждой строке
SELECT name, price, AVG(price) OVER(PARTITION BY category_id) as avg_cat_price FROM "medicines";


-- ==========================================
-- БЛОК 5: Подзапросы и CTE (5 шт)
-- ==========================================

-- 26. CTE: Общая прибыль
WITH net_p AS (SELECT (s.total_amount - (m.cost_price * s.quantity)) as p FROM "sales" s JOIN "medicines" m ON s.medicine_id = m.id)
SELECT SUM(p) as total_profit FROM net_p;

-- 27. Подзапрос: Товары дороже среднего
SELECT name, price FROM "medicines" WHERE price > (SELECT AVG(price) FROM "medicines");

-- 28. CTE: Самый прибыльный день
WITH daily AS (SELECT sale_date, SUM(total_amount) as s FROM "sales" GROUP BY sale_date)
SELECT * FROM daily WHERE s = (SELECT MAX(s) FROM daily);

-- 29. Подзапрос: Продажи самого дорогого лекарства
SELECT * FROM "sales" WHERE medicine_id = (SELECT id FROM "medicines" ORDER BY price DESC LIMIT 1);

-- 30. CTE: Категории с долей выручки > 10%
WITH total AS (SELECT SUM(total_amount) as g FROM "sales"),
cat_rev AS (SELECT c.name, SUM(s.total_amount) as r FROM "sales" s JOIN "medicines" m ON s.medicine_id = m.id JOIN "categories" c ON m.category_id = c.id GROUP BY c.name)
SELECT * FROM cat_rev WHERE r > (SELECT g * 0.1 FROM total);