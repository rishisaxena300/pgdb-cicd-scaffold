-- CAD-11 prerequisite: ENUM type
CREATE TYPE "APRA".ca_status_enum AS ENUM (
    'NEW',
    'ACTIVE',
    'CLOSED'
);
