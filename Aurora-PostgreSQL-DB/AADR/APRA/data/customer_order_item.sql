INSERT INTO "APRA".customer_order_item (item_id, order_id, order_date, product_name, quantity, unit_price) VALUES
 (1, 1, '2026-03-01', 'Widget', 2, 50.25),
 (2, 2, '2026-07-15', 'Gadget', 1, 75.00),
 (3, 3, '2027-02-01', 'Gizmo',  5, 42.05)
ON CONFLICT DO NOTHING;
SELECT setval(pg_get_serial_sequence('"APRA".customer_order_item', 'item_id'),
              GREATEST((SELECT MAX(item_id) FROM "APRA".customer_order_item), 1));
