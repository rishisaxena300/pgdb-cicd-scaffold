-- CAD-11: ENUM type prerequisite
CREATE TYPE "APRA".ca_status_enum AS ENUM (
    'NEW',
    'ACTIVE',
    'CLOSED'
);
