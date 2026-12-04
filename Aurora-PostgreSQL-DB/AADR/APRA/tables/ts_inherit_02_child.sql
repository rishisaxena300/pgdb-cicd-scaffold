-- TBL-14: Create a new table using INHERITS
CREATE TABLE "APRA".ts_inherit_new_child (
    child_value VARCHAR(100)
) INHERITS ("APRA".ts_inherit_new_parent);
