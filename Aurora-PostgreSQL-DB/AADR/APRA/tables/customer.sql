-- LOW case 2 (changed): email widened 250 -> 320; city NULL -> NOT NULL with default;
-- created_date default changed; new optional phone; new updated_date with datetime default.
CREATE TABLE "APRA".customer (
    customer_id   BIGSERIAL,
    customer_code VARCHAR(20)  NOT NULL,
    customer_name VARCHAR(200) NOT NULL,
    email         VARCHAR(320),
    city          VARCHAR(100) NOT NULL DEFAULT 'UNKNOWN',
    created_date  TIMESTAMP DEFAULT (CURRENT_TIMESTAMP AT TIME ZONE 'UTC'),
    phone         VARCHAR(30),
    updated_date  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_customer PRIMARY KEY (customer_id),
    CONSTRAINT uk_customer_code UNIQUE (customer_code)
);
