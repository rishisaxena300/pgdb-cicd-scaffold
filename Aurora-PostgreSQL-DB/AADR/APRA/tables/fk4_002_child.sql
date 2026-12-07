-- FK-04: ON DELETE CASCADE
CREATE TABLE "APRA".fk4_child (
    child_id INTEGER PRIMARY KEY,
    parent_id INTEGER NOT NULL,
    description VARCHAR(100),
    CONSTRAINT fk_fk4_child_parent
        FOREIGN KEY (parent_id)
        REFERENCES "APRA".fk4_parent(parent_id)
        ON DELETE CASCADE
);
