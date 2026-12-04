-- TBL-12: Parent table for inheritance
CREATE TABLE "APRA".ts_inherit_parent (
    id INTEGER NOT NULL,
    description VARCHAR(100),
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
