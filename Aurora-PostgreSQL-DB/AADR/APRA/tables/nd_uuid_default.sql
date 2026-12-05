-- DEF-05: Add UUID function default
CREATE TABLE "APRA".nd_uuid_default (
    id INTEGER PRIMARY KEY,
    uuid_value UUID DEFAULT gen_random_uuid()
);
