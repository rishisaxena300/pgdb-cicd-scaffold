CREATE TABLE "MAAS".m07_uq (
    id    integer      NOT NULL,
    email varchar(100),
    CONSTRAINT pk_m07_uq PRIMARY KEY (id),
    CONSTRAINT uq_m07_uq_email UNIQUE (email)
);
