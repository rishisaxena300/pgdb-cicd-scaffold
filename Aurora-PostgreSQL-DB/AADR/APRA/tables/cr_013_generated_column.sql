-- CDR-06: Drop the stored generated column total_amount
CREATE TABLE "APRA".cr_generated_column (
    id INTEGER PRIMARY KEY,
    quantity INTEGER NOT NULL,
    unit_price NUMERIC(10,2) NOT NULL
);
