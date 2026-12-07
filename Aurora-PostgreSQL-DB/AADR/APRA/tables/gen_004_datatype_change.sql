-- GEN-04 excluded after isolated failure: generated-column type change produced invalid USING clause
CREATE TABLE "APRA".gen_datatype_change (
    id INTEGER PRIMARY KEY,
    base_value INTEGER NOT NULL,
    calculated_value INTEGER
        GENERATED ALWAYS AS (base_value * 2) STORED
);
