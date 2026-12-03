CREATE TABLE "MAAS".m08_fk_b_child (
    child_id  integer NOT NULL,
    parent_id integer,
    CONSTRAINT pk_m08_fk_b_child PRIMARY KEY (child_id),
    CONSTRAINT fk_m08_child_parent FOREIGN KEY (parent_id) REFERENCES "MAAS".m08_fk_a_parent (id)
);
