-- TBL-12: Add inheritance relationship
CREATE TABLE "APRA".ts_inherit_child (
    child_code VARCHAR(20)
) INHERITS ("APRA".ts_inherit_parent);
