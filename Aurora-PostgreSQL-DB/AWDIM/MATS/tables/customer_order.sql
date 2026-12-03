-- HIGH 15: order_amount dropped.  HIGH 16: order_status shortened 20 -> 10, created_date TIMESTAMP -> DATE.
-- HIGH 17: uk_customer_order_number and fk_customer_order_customer removed.
-- HIGH 19: order_date renamed to placed_date.
CREATE TABLE "MATS".customer_order (
    order_id     BIGINT        NOT NULL,
    customer_id  BIGINT        NOT NULL,
    order_number VARCHAR(50)   NOT NULL,
    order_status VARCHAR(10)   NOT NULL,
    placed_date  DATE          NOT NULL,
    created_date DATE DEFAULT CURRENT_DATE,
    CONSTRAINT pk_customer_order PRIMARY KEY (order_id)
);
