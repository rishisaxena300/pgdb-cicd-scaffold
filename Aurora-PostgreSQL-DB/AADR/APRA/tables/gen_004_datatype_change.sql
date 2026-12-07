-- GEN-04: Change generated-column datatype INTEGER to BIGINT
CREATE TABLE "APRA".gen_datatype_change (
    id INTEGER PRIMARY KEY,
    base_value INTEGER NOT NULL,
    calculated_value BIGINT
        GENERATED ALWAYS AS (base_value * 2) STORED
);
