CREATE TABLE "MAAS".customer (
    customer_id   BIGSERIAL,
    customer_code VARCHAR(20)  NOT NULL,
    customer_name VARCHAR(200) NOT NULL,
    email         VARCHAR(250),
    city          VARCHAR(100),
    created_date  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_customer PRIMARY KEY (customer_id),
    CONSTRAINT uk_customer_code UNIQUE (customer_code)
);
