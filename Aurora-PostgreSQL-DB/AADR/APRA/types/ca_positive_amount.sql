-- CAD-12: DOMAIN type prerequisite
CREATE DOMAIN "APRA".ca_positive_amount AS NUMERIC(12,2)
    CHECK (VALUE >= 0);
