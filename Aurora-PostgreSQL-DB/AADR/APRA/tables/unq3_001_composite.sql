-- UNQ-03: Add composite unique constraint
CREATE TABLE "APRA".unq3_composite (
    id INTEGER PRIMARY KEY,
    column_a VARCHAR(20) NOT NULL,
    column_b VARCHAR(20) NOT NULL,
    description VARCHAR(100),
    CONSTRAINT uk_unq3_column_a_b UNIQUE (column_a, column_b)
);
