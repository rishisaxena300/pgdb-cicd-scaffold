-- CAD-15: Composite type prerequisite
CREATE TYPE "APRA".ca_address_type AS (
    address_line VARCHAR(100),
    city VARCHAR(50),
    postal_code VARCHAR(20)
);
