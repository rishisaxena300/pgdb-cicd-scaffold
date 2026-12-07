-- IDN-02: Drop identity property
CREATE TABLE "APRA".idn_drop_identity (
    id INTEGER NOT NULL,
    description VARCHAR(100),
    CONSTRAINT pk_idn_drop_identity PRIMARY KEY (id)
);
