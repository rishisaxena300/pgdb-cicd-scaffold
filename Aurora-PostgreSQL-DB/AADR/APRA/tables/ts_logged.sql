-- TBL-10: Change LOGGED table to UNLOGGED
CREATE UNLOGGED TABLE "APRA".ts_logged (
    id INTEGER PRIMARY KEY,
    description VARCHAR(100)
);
