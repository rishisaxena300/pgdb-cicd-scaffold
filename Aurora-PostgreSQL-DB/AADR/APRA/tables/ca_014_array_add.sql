-- CAD-10: Add an ARRAY column
CREATE TABLE "APRA".ca_array_add (
    id INTEGER PRIMARY KEY,
    description VARCHAR(100),
    tags TEXT[]
);
