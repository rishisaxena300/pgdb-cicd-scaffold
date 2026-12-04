-- TBL-13: Create a new table with a stored generated column
CREATE TABLE "APRA".ts_generated_new (
    id INTEGER PRIMARY KEY,
    quantity INTEGER NOT NULL,
    unit_price NUMERIC(10,2) NOT NULL,
    total_amount NUMERIC(12,2)
        GENERATED ALWAYS AS (quantity * unit_price) STORED
);
