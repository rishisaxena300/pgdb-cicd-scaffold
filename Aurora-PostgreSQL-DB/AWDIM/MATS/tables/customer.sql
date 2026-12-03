-- HIGH 16: customer_name shortened 200 -> 100.  HIGH 15: email column dropped.
-- HIGH 17: unique key uk_customer_code removed.  HIGH 20: tier added, filled, then NOT NULL.
CREATE TABLE "MATS".customer (
    customer_id   BIGSERIAL,
    customer_code VARCHAR(20)  NOT NULL,
    customer_name VARCHAR(100) NOT NULL,
    city          VARCHAR(100),
    created_date  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    tier          VARCHAR(20)  NOT NULL,
    CONSTRAINT pk_customer PRIMARY KEY (customer_id)
);
