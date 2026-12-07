-- FK-07: ON DELETE SET DEFAULT
CREATE TABLE "APRA".fk7_child (
    child_id INTEGER PRIMARY KEY,
    parent_id INTEGER NOT NULL DEFAULT 1,
    description VARCHAR(100),
    CONSTRAINT fk_fk7_child_parent
        FOREIGN KEY (parent_id)
        REFERENCES "APRA".fk7_parent(parent_id)
        ON DELETE SET DEFAULT
);
