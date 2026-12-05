-- CDR-03: Remove the FK-referenced parent column
-- reference_code and its unique constraint are absent by design.
CREATE TABLE "APRA".cr_fk_parent (
    parent_id INTEGER PRIMARY KEY,
    description VARCHAR(100)
);
