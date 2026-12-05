-- CAD-06: Add a stored generated column
CREATE TABLE "APRA".ca_stored_generated (
    id INTEGER PRIMARY KEY,
    quantity INTEGER NOT NULL,
    unit_price NUMERIC(10,2) NOT NULL,
    total_amount NUMERIC(12,2)
        GENERATED ALWAYS AS (quantity * unit_price) STORED
);
