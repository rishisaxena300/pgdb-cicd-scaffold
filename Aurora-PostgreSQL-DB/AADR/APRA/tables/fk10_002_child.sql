-- FK-10: Desired FK declaration
CREATE TABLE "APRA".fk10_child (
    child_id INTEGER PRIMARY KEY,
    parent_id INTEGER NOT NULL,
    description VARCHAR(100),
    CONSTRAINT fk_fk10_child_parent
        FOREIGN KEY (parent_id)
        REFERENCES "APRA".fk10_parent(parent_id)
);
