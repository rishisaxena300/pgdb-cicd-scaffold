-- CAD-16: Add representative PostgreSQL base-type columns
CREATE TABLE "APRA".ca_base_types_add (
    id INTEGER PRIMARY KEY,
    description VARCHAR(100),
    amount NUMERIC(12,2),
    short_text VARCHAR(50),
    fixed_code CHAR(5),
    binary_value BYTEA,
    network_address INET,
    duration INTERVAL,
    active_flag BOOLEAN,
    bit_flag BIT(1),
    search_vector TSVECTOR,
    integer_range INT4RANGE
);
