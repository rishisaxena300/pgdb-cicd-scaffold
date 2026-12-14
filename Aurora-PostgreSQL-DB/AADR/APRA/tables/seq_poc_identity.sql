-- POC: Identity-backed sequence created automatically by PostgreSQL
CREATE TABLE "APRA".seq_poc_identity (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    description VARCHAR(100)
);
