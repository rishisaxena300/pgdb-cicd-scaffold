-- FK-08: DEFERRABLE
CREATE TABLE "APRA".fk8_child (
    child_id INTEGER PRIMARY KEY,
    parent_id INTEGER NOT NULL,
    description VARCHAR(100),
    CONSTRAINT fk_fk8_child_parent
        FOREIGN KEY (parent_id)
        REFERENCES "APRA".fk8_parent(parent_id)
        DEFERRABLE INITIALLY IMMEDIATE
);
