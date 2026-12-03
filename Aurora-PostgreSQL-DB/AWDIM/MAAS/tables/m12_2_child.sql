CREATE TABLE "MAAS".m12_2_child (
    child_id  integer NOT NULL,
    parent_id integer NOT NULL,
    note      varchar(50),
    CONSTRAINT pk_m12_2_child PRIMARY KEY (child_id),
    CONSTRAINT fk_m12_child_parent FOREIGN KEY (parent_id) REFERENCES "MAAS".m12_1_parent (parent_id)
);
