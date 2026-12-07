-- FK-05: ON DELETE RESTRICT
CREATE TABLE "APRA".fk5_child (
    child_id INTEGER PRIMARY KEY,
    parent_id INTEGER NOT NULL,
    description VARCHAR(100),
    CONSTRAINT fk_fk5_child_parent
        FOREIGN KEY (parent_id)
        REFERENCES "APRA".fk5_parent(parent_id)
        ON DELETE RESTRICT
);
