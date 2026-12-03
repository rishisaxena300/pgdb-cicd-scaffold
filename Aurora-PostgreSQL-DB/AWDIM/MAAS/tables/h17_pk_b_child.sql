CREATE TABLE "MAAS".h17_pk_b_child (
    child_id  integer NOT NULL,
    parent_id integer NOT NULL,
    CONSTRAINT pk_h17_child PRIMARY KEY (child_id),
    CONSTRAINT fk_h17_child_parent FOREIGN KEY (parent_id) REFERENCES "MAAS".h17_pk_a_parent (id)
);
