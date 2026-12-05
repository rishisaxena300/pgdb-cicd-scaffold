-- NUL-06: Drop NOT NULL on an empty table
CREATE TABLE "APRA".nd_null_empty (
    id INTEGER PRIMARY KEY,
    value_col VARCHAR(50)
);
