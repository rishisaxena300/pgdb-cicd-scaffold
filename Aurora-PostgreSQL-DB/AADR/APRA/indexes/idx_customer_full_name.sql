-- HIGH 19: index renamed from idx_customer_name
CREATE INDEX idx_customer_full_name ON "APRA".customer (customer_name);
