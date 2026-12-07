-- GEN-01: Add stored generated column
CREATE TABLE "APRA".gen_add_column (
    id INTEGER PRIMARY KEY,
    base_value INTEGER NOT NULL,
    calculated_value INTEGER
        GENERATED ALWAYS AS (base_value * 2) STORED
);
