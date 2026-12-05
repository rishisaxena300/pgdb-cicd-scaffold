-- CMD-07: numeric(10,2) to numeric(18,4)
CREATE TABLE "APRA".cmd_numeric_widen (
    id INTEGER PRIMARY KEY,
    value_col NUMERIC(18,4)
);
