-- CAD-08: Add a UUID column
CREATE TABLE "APRA".ca_uuid_add (
    id INTEGER PRIMARY KEY,
    description VARCHAR(100),
    uuid_value UUID
);
