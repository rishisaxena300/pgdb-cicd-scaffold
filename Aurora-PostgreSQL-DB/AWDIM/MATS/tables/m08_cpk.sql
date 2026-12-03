CREATE TABLE "MATS".m08_cpk (
    order_id integer     NOT NULL,
    line_no  integer     NOT NULL,
    item     varchar(50),
    CONSTRAINT pk_m08_cpk PRIMARY KEY (order_id, line_no)
);
