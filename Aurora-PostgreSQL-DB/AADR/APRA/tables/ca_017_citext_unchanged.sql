-- CAD-13 blocked: citext extension is absent.
-- Keep the baseline table unchanged so it is not dropped.
CREATE TABLE "APRA".ca_citext_add (
    id INTEGER PRIMARY KEY,
    description VARCHAR(100)
);
