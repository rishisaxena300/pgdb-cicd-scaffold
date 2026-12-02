-- LOW case 4 (changed): new column added at the END
CREATE OR REPLACE VIEW "APRA".vw_customer_order_summary AS
SELECT c.customer_id,
       c.customer_name,
       COUNT(o.order_id)   total_orders,
       SUM(o.order_amount) total_amount,
       MAX(o.order_date)   last_order_date
FROM "APRA".customer c
LEFT JOIN "APRA".customer_order o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name;
