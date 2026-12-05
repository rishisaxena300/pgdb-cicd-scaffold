-- CDR-03: Keep the child column but remove its FK dependency
CREATE TABLE "APRA".cr_fk_child (
    child_id INTEGER PRIMARY KEY,
    parent_reference_code VARCHAR(20) NOT NULL,
    description VARCHAR(100)
);
