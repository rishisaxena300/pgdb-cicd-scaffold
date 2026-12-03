CREATE TABLE "MAAS".m07_ck (
    id     integer       NOT NULL,
    amount numeric(12,2) NOT NULL,
    CONSTRAINT pk_m07_ck PRIMARY KEY (id),
    CONSTRAINT ck_m07_ck_amount CHECK (amount >= 0)
);
