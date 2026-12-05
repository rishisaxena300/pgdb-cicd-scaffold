-- NUL-07: Drop NOT NULL while retaining the default
CREATE TABLE "APRA".nd_null_default (
    id INTEGER PRIMARY KEY,
    value_col VARCHAR(50) DEFAULT 'BASE'
);
