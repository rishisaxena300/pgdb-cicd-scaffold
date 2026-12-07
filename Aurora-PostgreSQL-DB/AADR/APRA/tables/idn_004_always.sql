-- IDN-04: Change BY DEFAULT to ALWAYS
CREATE TABLE "APRA".idn_always (
    id INTEGER GENERATED ALWAYS AS IDENTITY,
    description VARCHAR(100),
    CONSTRAINT pk_idn_always PRIMARY KEY (id)
);
