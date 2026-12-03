-- Datos ficticios para una base recién creada con schema.sql.
BEGIN;
SET LOCAL search_path TO public;

INSERT INTO roles (name, created_at, updated_at)
VALUES ('Administrador', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP);

INSERT INTO users (name, email, password, role_id, created_at, updated_at)
SELECT 'Administradora de demostración', 'demo@example.test', '$2y$10$pivID2nmNMGspo/8UmGuKe6dJta45pbCSF7oR8CTg2ImpbR4myv1m',
       id, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM roles WHERE name = 'Administrador';

INSERT INTO products (sku, name, description, price_cents, minimum_stock, stock, created_at, updated_at) VALUES
('SSD-500', 'SSD NVMe de 500 GB', 'Almacenamiento interno para equipos de escritorio', 39990, 4, 10, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
('HUB-USB', 'Hub USB de cuatro puertos', 'Accesorio para portátiles', 8990, 5, 3, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
('UPS-650', 'UPS de 650 VA', 'Respaldo básico para estación de trabajo', 32990, 2, 0, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP),
('MOUSE-USB', 'Mouse óptico USB', 'Accesorio de oficina', 4990, 5, 20, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP);

INSERT INTO stock_entries (product_id, user_id, usuario_registro_id, branch_id, quantity, note, created_at, updated_at)
SELECT p.id, u.id, u.id, (SELECT id FROM branches WHERE code = 'PRINCIPAL'), e.quantity, 'Recepción inicial de demostración', CURRENT_TIMESTAMP - INTERVAL '1 day', CURRENT_TIMESTAMP - INTERVAL '1 day'
FROM (VALUES ('SSD-500', 12), ('HUB-USB', 4), ('MOUSE-USB', 20)) AS e(sku, quantity)
JOIN products p USING (sku)
CROSS JOIN users u
WHERE u.email = 'demo@example.test';

WITH new_sale AS (
    INSERT INTO sales (user_id, usuario_registro_id, branch_id, customer, total_cents, created_at, updated_at)
    SELECT id, id, (SELECT id FROM branches WHERE code = 'PRINCIPAL'), 'María Quispe', 88970, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
    FROM users WHERE email = 'demo@example.test'
    RETURNING id, usuario_registro_id
)
INSERT INTO sale_lines (sale_id, product_id, usuario_registro_id, quantity, unit_price_cents, created_at, updated_at)
SELECT new_sale.id, p.id, new_sale.usuario_registro_id, l.quantity, p.price_cents, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM (VALUES ('SSD-500', 2), ('HUB-USB', 1)) AS l(sku, quantity)
JOIN products p USING (sku)
CROSS JOIN new_sale;

-- Segundo local, venta e ingreso de muestra en Principal y equipos serializados en Zona Sur.
INSERT INTO branches (code, name, address, created_at, updated_at)
VALUES ('SUR', 'Sucursal Zona Sur', 'La Paz, Zona Sur', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP);

INSERT INTO categories (name, description, created_at, updated_at)
VALUES ('Computadoras', 'Equipos administrados por número de serie', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP);

INSERT INTO customers (name, document, created_at, updated_at)
VALUES ('María Quispe', 'DEMO001', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP);

UPDATE sales SET customer_id = (SELECT id FROM customers WHERE document = 'DEMO001')
WHERE customer = 'María Quispe';

INSERT INTO products (sku, name, price_cents, minimum_stock, stock, category_id, requires_serial, created_at, updated_at)
SELECT 'LAP-DEMO', 'Portátil de demostración', 459990, 1, 2, id, TRUE, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM categories WHERE name = 'Computadoras';

WITH receipt_entry AS (
    INSERT INTO stock_entries (product_id, user_id, usuario_registro_id, branch_id, quantity, note, created_at, updated_at)
    SELECT p.id, u.id, u.id, b.id, 2, 'Equipos de demostración', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
    FROM products p CROSS JOIN users u CROSS JOIN branches b
    WHERE p.sku = 'LAP-DEMO' AND u.email = 'demo@example.test' AND b.code = 'SUR'
    RETURNING id, product_id, user_id, branch_id
)
INSERT INTO serial_units (stock_entry_id, product_id, branch_id, serial, usuario_registro_id, created_at, updated_at)
SELECT id, product_id, branch_id, serials.serial, user_id, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM receipt_entry CROSS JOIN (VALUES ('CLICK-DEMO-001'), ('CLICK-DEMO-002')) AS serials(serial);

INSERT INTO branch_stocks (branch_id, product_id, quantity, created_at, updated_at)
SELECT b.id, p.id, p.stock, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM products p JOIN branches b ON b.code = CASE WHEN p.requires_serial THEN 'SUR' ELSE 'PRINCIPAL' END
WHERE p.stock > 0;

COMMIT;
