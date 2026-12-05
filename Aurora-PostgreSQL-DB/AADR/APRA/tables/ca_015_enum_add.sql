-- CAD-11: Add an ENUM column
CREATE TABLE "APRA".ca_enum_add (
    id INTEGER PRIMARY KEY,
    description VARCHAR(100),
    status "APRA".ca_status_enum
);
