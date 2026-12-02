-- LOW case 2 (changed): quantity INTEGER -> BIGINT (datatype change); unit_price NOT NULL -> NULL.
CREATE TABLE "APRA".customer_order_item (
    item_id      BIGSERIAL,
    order_id     BIGINT        NOT NULL,
    order_date   DATE          NOT NULL,
    product_name VARCHAR(200)  NOT NULL,
    quantity     BIGINT        NOT NULL,
    unit_price   NUMERIC(12,2),
    CONSTRAINT pk_customer_order_item PRIMARY KEY (item_id),
    CONSTRAINT fk_order_item_order FOREIGN KEY (order_id, order_date) REFERENCES "APRA".customer_order (order_id, order_date)
);
