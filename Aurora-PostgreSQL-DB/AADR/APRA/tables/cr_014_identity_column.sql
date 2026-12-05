-- CDR-07: Drop identity_id and its unique constraint
CREATE TABLE "APRA".cr_identity_column (
    row_id INTEGER PRIMARY KEY,
    description VARCHAR(100)
);
