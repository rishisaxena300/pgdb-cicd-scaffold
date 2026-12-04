-- TBL-12: Create a new table with an identity column
CREATE TABLE "APRA".ts_identity_new (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    description VARCHAR(100)
);
