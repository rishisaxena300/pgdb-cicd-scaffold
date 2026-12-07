-- FK-11: Desired FK is validated
CREATE TABLE "APRA".fk11_child (
    child_id INTEGER PRIMARY KEY,
    parent_id INTEGER NOT NULL,
    description VARCHAR(100),
    CONSTRAINT fk_fk11_child_parent
        FOREIGN KEY (parent_id)
        REFERENCES "APRA".fk11_parent(parent_id)
);
