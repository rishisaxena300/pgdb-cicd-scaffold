CREATE TABLE "APRA".customer_order (
    order_id BIGINT NOT NULL,
    customer_id BIGINT NOT NULL,
    order_number VARCHAR(50) NOT NULL,
    order_amount NUMERIC(12,2) NOT NULL,
    order_status VARCHAR(20) NOT NULL,
    order_date DATE NOT NULL,
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_customer_order PRIMARY KEY (order_id, order_date),
    CONSTRAINT uk_customer_order_number UNIQUE (order_number, order_date)
) PARTITION BY RANGE (order_date);

ALTER TABLE "APRA".customer_order
    OWNER TO cfs_admin;

GRANT SELECT ON TABLE "APRA".customer_order
    TO bach2_db_plan, bach2_db_deploy;
