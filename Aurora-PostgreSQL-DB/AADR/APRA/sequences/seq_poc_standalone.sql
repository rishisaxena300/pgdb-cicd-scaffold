-- POC: Standalone sequence
CREATE SEQUENCE "APRA".seq_poc_standalone
    START WITH 100
    INCREMENT BY 1
    MINVALUE 1
    CACHE 1
    NO CYCLE;
