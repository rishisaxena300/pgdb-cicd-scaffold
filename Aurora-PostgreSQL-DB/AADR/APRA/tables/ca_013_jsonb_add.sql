-- CAD-09: Add a JSONB column
CREATE TABLE "APRA".ca_jsonb_add (
    id INTEGER PRIMARY KEY,
    description VARCHAR(100),
    json_value JSONB
);
