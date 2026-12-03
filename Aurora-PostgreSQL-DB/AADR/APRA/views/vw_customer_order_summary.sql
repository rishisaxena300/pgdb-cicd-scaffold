-- HIGH 15: total_amount removed because order_amount column is dropped
CREATE OR REPLACE VIEW "APRA".vw_customer_order_summary AS
SELECT c.customer_id,
       c.customer_name,
       COUNT(o.order_id) total_orders
FROM "APRA".customer c
LEFT JOIN "APRA".customer_order o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name;
