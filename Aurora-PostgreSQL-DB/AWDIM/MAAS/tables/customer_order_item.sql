CREATE TABLE "MAAS".customer_order_item (
    item_id      BIGSERIAL,
    order_id     BIGINT        NOT NULL,
    product_name VARCHAR(200)  NOT NULL,
    quantity     INTEGER       NOT NULL,
    unit_price   NUMERIC(12,2) NOT NULL,
    CONSTRAINT pk_customer_order_item PRIMARY KEY (item_id),
    CONSTRAINT fk_order_item_order FOREIGN KEY (order_id) REFERENCES "MAAS".customer_order (order_id)
);
