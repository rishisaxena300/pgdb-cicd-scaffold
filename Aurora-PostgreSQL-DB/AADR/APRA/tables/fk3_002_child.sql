-- FK-03: Move FK from parent_id_old to parent_id_new
CREATE TABLE "APRA".fk3_child (
    child_id INTEGER PRIMARY KEY,
    parent_id_old INTEGER NOT NULL,
    parent_id_new INTEGER NOT NULL,
    description VARCHAR(100),
    CONSTRAINT fk_fk3_child_parent
        FOREIGN KEY (parent_id_new)
        REFERENCES "APRA".fk3_parent(parent_id)
);
