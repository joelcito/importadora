-- Datos ficticios para una base recién creada con schema.sql.
BEGIN;
SET LOCAL search_path TO public;

INSERT INTO roles (name, permissions, created_at, updated_at) VALUES
    ('Administrador', '[]', now(), now()),
    ('Vendedor', '["manage-customers","view-inventory","sell","invoice"]', now(), now()),
    ('Encargado', '["view-inventory","receive-stock"]', now(), now());

INSERT INTO users (name, email, password, role_id, created_at, updated_at)
SELECT demo.name, demo.email,
       '$2y$10$pivID2nmNMGspo/8UmGuKe6dJta45pbCSF7oR8CTg2ImpbR4myv1m',
       roles.id, now(), now()
FROM (VALUES
    ('Administrador', 'Administradora de demostración', 'demo@example.test'),
    ('Vendedor', 'Daniel Vargas', 'ventas@example.test'),
    ('Encargado', 'Rocío Flores', 'inventario@example.test')
) AS demo(role, name, email)
JOIN roles ON roles.name = demo.role;

INSERT INTO branches (code, name, address, created_at, updated_at) VALUES
    ('PRINCIPAL', 'Sucursal Centro', 'La Paz, Centro', now(), now()),
    ('SUR', 'Sucursal Zona Sur', 'La Paz, Zona Sur', now(), now());

INSERT INTO customers (name, document, created_at, updated_at) VALUES
    ('María Quispe', 'DEMO001', now(), now()),
    ('Ana Pérez', 'DEMO002', now(), now()),
    ('Luis Mamani', 'DEMO003', now(), now());

INSERT INTO categories (name, created_at, updated_at) VALUES
    ('Computadoras', now(), now()),
    ('Accesorios', now(), now());

INSERT INTO products (sku, name, price_cents, minimum_stock, category_id, requires_serial, created_at, updated_at)
SELECT item.sku, item.name, item.price, item.minimum, categories.id, item.serialized, now(), now()
FROM (VALUES
    ('SSD-500', 'SSD NVMe de 500 GB', 39990, 4, 'Accesorios', false),
    ('HUB-USB', 'Hub USB de cuatro puertos', 8990, 5, 'Accesorios', false),
    ('LAP-DEMO', 'Portátil de demostración', 459990, 1, 'Computadoras', true),
    ('UPS-650', 'Respaldo básico de energía', 32990, 2, 'Accesorios', false)
) AS item(sku, name, price, minimum, category, serialized)
JOIN categories ON categories.name = item.category;

INSERT INTO stock_entries (branch_id, product_id, user_id, usuario_registro_id, quantity, note, created_at, updated_at)
SELECT branches.id, products.id, users.id, users.id, entry.quantity, 'Recepción inicial',
       now() - interval '7 days', now() - interval '7 days'
FROM (VALUES
    ('PRINCIPAL', 'SSD-500', 12), ('SUR', 'SSD-500', 6),
    ('PRINCIPAL', 'HUB-USB', 4), ('SUR', 'HUB-USB', 9),
    ('PRINCIPAL', 'LAP-DEMO', 1), ('SUR', 'LAP-DEMO', 2)
) AS entry(branch, sku, quantity)
JOIN branches ON branches.code = entry.branch
JOIN products ON products.sku = entry.sku
JOIN users ON users.email = 'inventario@example.test';

-- Cada operación usa un cliente distinto para correlacionar encabezados y líneas.
WITH demo_lines(branch, document, days_ago, sku, quantity) AS (VALUES
    ('PRINCIPAL', 'DEMO001', 5, 'SSD-500', 2),
    ('PRINCIPAL', 'DEMO001', 5, 'HUB-USB', 1),
    ('SUR', 'DEMO002', 3, 'LAP-DEMO', 1),
    ('SUR', 'DEMO003', 1, 'SSD-500', 1),
    ('SUR', 'DEMO003', 1, 'HUB-USB', 2)
), sale_totals AS (
    SELECT demo_lines.branch, demo_lines.document, demo_lines.days_ago,
           SUM(products.price_cents * demo_lines.quantity) AS total
    FROM demo_lines JOIN products USING (sku)
    GROUP BY demo_lines.branch, demo_lines.document, demo_lines.days_ago
), demo_sales AS (
    INSERT INTO sales (branch_id, customer_id, customer, user_id, usuario_registro_id, total_cents, created_at, updated_at)
    SELECT branches.id, customers.id, customers.name, users.id, users.id, sale_totals.total,
           now() - make_interval(days => days_ago), now() - make_interval(days => days_ago)
    FROM sale_totals
    JOIN branches ON branches.code = sale_totals.branch
    JOIN customers USING (document)
    JOIN users ON users.email = 'ventas@example.test'
    RETURNING id, customer_id, usuario_registro_id, created_at
)
INSERT INTO sale_lines (sale_id, product_id, usuario_registro_id, quantity, unit_price_cents, created_at, updated_at)
SELECT demo_sales.id, products.id, demo_sales.usuario_registro_id, demo_lines.quantity,
       products.price_cents, demo_sales.created_at, demo_sales.created_at
FROM demo_sales
JOIN customers ON customers.id = demo_sales.customer_id
JOIN demo_lines USING (document)
JOIN products USING (sku);

INSERT INTO serial_units (branch_id, product_id, stock_entry_id, serial, sale_line_id, usuario_registro_id, created_at, updated_at)
SELECT branches.id, products.id, stock_entries.id, units.serial, sale_lines.id,
       stock_entries.usuario_registro_id, stock_entries.created_at, COALESCE(sale_lines.updated_at, stock_entries.updated_at)
FROM (VALUES
    ('PRINCIPAL', 'CLICK-CENTRO-001', NULL),
    ('SUR', 'CLICK-SUR-001', 'DEMO002'),
    ('SUR', 'CLICK-SUR-002', NULL)
) AS units(branch, serial, buyer)
JOIN branches ON branches.code = units.branch
JOIN products ON products.sku = 'LAP-DEMO'
JOIN stock_entries ON stock_entries.branch_id = branches.id AND stock_entries.product_id = products.id
LEFT JOIN customers ON customers.document = units.buyer
LEFT JOIN sales ON sales.customer_id = customers.id AND sales.branch_id = branches.id
LEFT JOIN sale_lines ON sale_lines.sale_id = sales.id AND sale_lines.product_id = products.id;

-- Derivar los saldos del mismo historial que consultan los reportes.
INSERT INTO branch_stocks (branch_id, product_id, quantity, created_at, updated_at)
SELECT branch_id, product_id, SUM(delta), now(), now()
FROM (
    SELECT branch_id, product_id, quantity AS delta FROM stock_entries
    UNION ALL
    SELECT sales.branch_id, sale_lines.product_id, -sale_lines.quantity
    FROM sale_lines JOIN sales ON sales.id = sale_lines.sale_id
) AS movements
GROUP BY branch_id, product_id;

UPDATE products
SET stock = totals.quantity
FROM (SELECT product_id, SUM(quantity) AS quantity FROM branch_stocks GROUP BY product_id) AS totals
WHERE products.id = totals.product_id;

COMMIT;
