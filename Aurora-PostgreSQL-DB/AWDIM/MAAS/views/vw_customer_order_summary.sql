-- HIGH 15: total_amount removed because order_amount column is dropped
CREATE OR REPLACE VIEW "MAAS".vw_customer_order_summary AS
SELECT c.customer_id,
       c.customer_name,
       COUNT(o.order_id) total_orders
FROM "MAAS".customer c
LEFT JOIN "MAAS".customer_order o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name;
