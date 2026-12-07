-- PK-05: Change parent PK datatype INTEGER to BIGINT
CREATE TABLE "APRA".pk5_parent (
    parent_id BIGINT PRIMARY KEY,
    description VARCHAR(100)
);
