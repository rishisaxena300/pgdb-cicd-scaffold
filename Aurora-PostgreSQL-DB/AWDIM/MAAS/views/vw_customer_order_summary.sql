CREATE OR REPLACE VIEW "MAAS".vw_customer_order_summary AS
SELECT c.customer_id,
       c.customer_name,
       COUNT(o.order_id)   total_orders,
       SUM(o.order_amount) total_amount
FROM "MAAS".customer c
LEFT JOIN "MAAS".customer_order o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name;
