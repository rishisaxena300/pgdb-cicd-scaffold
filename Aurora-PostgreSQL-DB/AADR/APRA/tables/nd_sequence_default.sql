-- DEF-04: Add sequence-based default
CREATE TABLE "APRA".nd_sequence_default (
    id INTEGER PRIMARY KEY
        DEFAULT nextval('"APRA".nd_sequence_default_seq'::regclass),
    description VARCHAR(100)
);
