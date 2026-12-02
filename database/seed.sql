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

INSERT INTO stock_entries (product_id, user_id, quantity, note, created_at, updated_at)
SELECT p.id, u.id, e.quantity, 'Recepción inicial de demostración', CURRENT_TIMESTAMP - INTERVAL '1 day', CURRENT_TIMESTAMP - INTERVAL '1 day'
FROM (VALUES ('SSD-500', 12), ('HUB-USB', 4), ('MOUSE-USB', 20)) AS e(sku, quantity)
JOIN products p USING (sku)
CROSS JOIN users u
WHERE u.email = 'demo@example.test';

WITH new_sale AS (
    INSERT INTO sales (user_id, customer, total_cents, created_at, updated_at)
    SELECT id, 'María Quispe', 88970, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
    FROM users WHERE email = 'demo@example.test'
    RETURNING id
)
INSERT INTO sale_lines (sale_id, product_id, quantity, unit_price_cents, created_at, updated_at)
SELECT new_sale.id, p.id, l.quantity, p.price_cents, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
FROM (VALUES ('SSD-500', 2), ('HUB-USB', 1)) AS l(sku, quantity)
JOIN products p USING (sku)
CROSS JOIN new_sale;

COMMIT;
