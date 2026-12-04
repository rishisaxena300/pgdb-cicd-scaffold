-- TBL-05: Keep child table but remove its FK before dropping ts_parent
CREATE TABLE "APRA".ts_child (
    child_id INTEGER PRIMARY KEY,
    parent_id INTEGER NOT NULL,
    child_name VARCHAR(100)
);
