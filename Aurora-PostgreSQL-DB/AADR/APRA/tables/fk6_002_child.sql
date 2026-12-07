-- FK-06: ON DELETE SET NULL
CREATE TABLE "APRA".fk6_child (
    child_id INTEGER PRIMARY KEY,
    parent_id INTEGER,
    description VARCHAR(100),
    CONSTRAINT fk_fk6_child_parent
        FOREIGN KEY (parent_id)
        REFERENCES "APRA".fk6_parent(parent_id)
        ON DELETE SET NULL
);
