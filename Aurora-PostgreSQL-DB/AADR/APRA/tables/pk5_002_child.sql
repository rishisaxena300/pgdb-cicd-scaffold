-- PK-05: Change child FK column datatype together with parent PK
CREATE TABLE "APRA".pk5_child (
    child_id INTEGER PRIMARY KEY,
    parent_id BIGINT NOT NULL,
    description VARCHAR(100),
    CONSTRAINT fk_pk5_child_parent
        FOREIGN KEY (parent_id)
        REFERENCES "APRA".pk5_parent(parent_id)
);
