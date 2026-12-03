-- HIGH 19: index renamed from idx_customer_order_date
CREATE INDEX idx_customer_order_placed_date ON "MAAS".customer_order (placed_date);
