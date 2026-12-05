-- CAD-15: Add a composite-type column
CREATE TABLE "APRA".ca_composite_add (
    id INTEGER PRIMARY KEY,
    description VARCHAR(100),
    address "APRA".ca_address_type
);
