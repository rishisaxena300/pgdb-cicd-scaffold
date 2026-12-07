-- GEN-02: Change generated expression from * 2 to * 3
CREATE TABLE "APRA".gen_modify_expression (
    id INTEGER PRIMARY KEY,
    base_value INTEGER NOT NULL,
    calculated_value INTEGER
        GENERATED ALWAYS AS (base_value * 3) STORED
);
