INSERT INTO "MATS".customer_order (order_id, customer_id, order_number, order_amount, order_status, order_date) VALUES
 (1, (SELECT customer_id FROM "MATS".customer WHERE customer_code='C001'), 'ORD-0001', 100.50, 'NEW',     '2026-03-01'),
 (2, (SELECT customer_id FROM "MATS".customer WHERE customer_code='C002'),  'ORD-0002',  75.00, 'SHIPPED', '2026-07-15'),
 (3, (SELECT customer_id FROM "MATS".customer WHERE customer_code='C003'),  'ORD-0003', 210.25, 'NEW',     '2027-02-01')
ON CONFLICT DO NOTHING;
