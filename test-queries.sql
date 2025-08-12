-- Queries de teste para demonstrar o controle de acesso com OPA

-- 1. Query básica - deve funcionar para todos os usuários com permissão SELECT
SELECT name, department, salary FROM postgresql.public.users LIMIT 5;

-- 2. Query com colunas sensíveis - deve ser filtrada para analistas
SELECT * FROM postgresql.public.users;

-- 3. Query de JOIN - teste de performance com OPA
SELECT
    u.name,
    u.department,
    p.name as product_name,
    s.total_amount,
    s.sale_date
FROM postgresql.public.users u
JOIN postgresql.public.sales s ON u.id = s.user_id
JOIN postgresql.public.products p ON s.product_id = p.id;

-- 4. Query de agregação
SELECT
    department,
    COUNT(*) as employee_count,
    AVG(salary) as avg_salary
FROM postgresql.public.users
GROUP BY department;

-- 5. Query CREATE TABLE - só deve funcionar para engineers/admin
CREATE TABLE postgresql.public.test_table (
    id INTEGER,
    name VARCHAR(100)
);

-- 6. Query INSERT - só deve funcionar para engineers/admin
INSERT INTO postgresql.public.products (name, category, price)
VALUES ('Test Product', 'test', 9.99);

-- 7. Query com filtro por data
SELECT * FROM postgresql.public.sales
WHERE sale_date >= DATE '2024-01-17';

-- 8. Query usando memory catalog para testes
CREATE TABLE memory.default.temp_data AS
SELECT department, COUNT(*) as count
FROM postgresql.public.users
GROUP BY department;

-- 9. Query de JOIN com Row Filter (has_3p_access_control) em múltiplas tabelas
-- A política aplica filtro para não-admins: has_3p_access_control = false
SELECT
    c.full_name,
    c.segment,
    o.id as order_id,
    o.status,
    p.name as product_name,
    o.total_amount,
    o.order_date
FROM postgresql.public.orders o
JOIN postgresql.public.customers c ON o.customer_id = c.id
JOIN postgresql.public.products p ON o.product_id = p.id
ORDER BY o.order_date DESC;

-- 10. Agregação com filtro implicado (deve excluir linhas 3P para não-admin)
SELECT
    c.segment,
    COUNT(*) AS orders_count,
    ROUND(SUM(o.total_amount), 2) AS revenue
FROM postgresql.public.orders o
JOIN postgresql.public.customers c ON o.customer_id = c.id
GROUP BY c.segment
ORDER BY revenue DESC;

-- 11. Subquery + Window function validando filtragem
WITH base AS (
    SELECT
        c.country,
        o.id,
        o.total_amount,
        o.order_date
    FROM postgresql.public.orders o
    JOIN postgresql.public.customers c ON o.customer_id = c.id
)
SELECT
    country,
    COUNT(*) AS num_orders,
    ROUND(AVG(total_amount), 2) AS avg_order,
    MAX(order_date) AS last_order,
    RANK() OVER (ORDER BY COUNT(*) DESC) AS country_rank
FROM base
GROUP BY country
ORDER BY num_orders DESC;

-- 12. Imobiliário: JOIN entre listings e propriedades (não-admin deve ver apenas listings com has_3p_access_control=false)
SELECT
    l.id AS listing_id,
    p.address,
    p.city,
    l.listing_price,
    l.status,
    l.has_3p_access_control
FROM postgresql.public.listings l
JOIN postgresql.public.properties p ON l.property_id = p.id
ORDER BY l.id;

-- 13. Imobiliário: JOIN completo incluindo owners e agents
SELECT
    l.id AS listing_id,
    p.city,
    o.full_name AS owner_name,
    a.full_name AS agent_name,
    l.listing_price,
    l.status
FROM postgresql.public.listings l
JOIN postgresql.public.properties p ON l.property_id = p.id
JOIN postgresql.public.owners o ON l.owner_id = o.id
JOIN postgresql.public.agents a ON l.agent_id = a.id
ORDER BY l.listing_price DESC;

-- 14. Imobiliário: Vendas com filtro (não-admin não deve ver vendas 3P)
SELECT
    s.id AS sale_id,
    l.id AS listing_id,
    p.city,
    s.buyer_name,
    s.sale_price,
    s.sale_date
FROM postgresql.public.real_estate_sales s
JOIN postgresql.public.listings l ON s.listing_id = l.id
JOIN postgresql.public.properties p ON l.property_id = p.id
ORDER BY s.sale_date DESC;

-- 15. Imobiliário: Agregação por cidade (filtro deve impactar totais)
SELECT
    p.city,
    COUNT(*) AS num_sales,
    ROUND(SUM(s.sale_price), 2) AS total_sales
FROM postgresql.public.real_estate_sales s
JOIN postgresql.public.listings l ON s.listing_id = l.id
JOIN postgresql.public.properties p ON l.property_id = p.id
GROUP BY p.city
ORDER BY total_sales DESC;
