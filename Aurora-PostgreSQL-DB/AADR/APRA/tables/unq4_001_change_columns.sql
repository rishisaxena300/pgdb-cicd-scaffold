-- UNQ-04: Change unique key from column_c to (column_c, column_d)
CREATE TABLE "APRA".unq4_change_columns (
    id INTEGER PRIMARY KEY,
    column_c VARCHAR(20) NOT NULL,
    column_d VARCHAR(20) NOT NULL,
    description VARCHAR(100),
    CONSTRAINT uk_unq4_column_c_d UNIQUE (column_c, column_d)
);
