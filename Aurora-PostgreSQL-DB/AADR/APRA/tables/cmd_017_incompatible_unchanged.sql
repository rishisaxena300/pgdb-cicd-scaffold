-- CMD-17 tested separately: incompatible conversion generates invalid rollback cast
CREATE TABLE "APRA".cmd_incompatible_conversion (
    id INTEGER PRIMARY KEY,
    value_col JSONB
);
