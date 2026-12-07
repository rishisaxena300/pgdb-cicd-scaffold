-- FK-09: INITIALLY DEFERRED
CREATE TABLE "APRA".fk9_child (
    child_id INTEGER PRIMARY KEY,
    parent_id INTEGER NOT NULL,
    description VARCHAR(100),
    CONSTRAINT fk_fk9_child_parent
        FOREIGN KEY (parent_id)
        REFERENCES "APRA".fk9_parent(parent_id)
        DEFERRABLE INITIALLY DEFERRED
);
