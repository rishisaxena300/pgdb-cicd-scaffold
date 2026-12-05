-- CDR-05: Drop indexed_value and its dependent index
CREATE TABLE "APRA".cr_indexed_column (
    id INTEGER PRIMARY KEY,
    description VARCHAR(100)
);
