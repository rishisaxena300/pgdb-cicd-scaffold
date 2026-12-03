CREATE TABLE "MATS".m08_fk_b_child (
    child_id  integer NOT NULL,
    parent_id integer,
    CONSTRAINT pk_m08_fk_b_child PRIMARY KEY (child_id)
);
