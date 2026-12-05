-- CAD-12: Add a DOMAIN column
CREATE TABLE "APRA".ca_domain_add (
    id INTEGER PRIMARY KEY,
    description VARCHAR(100),
    amount "APRA".ca_positive_amount
);
