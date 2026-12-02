-- LOW case 6: new procedure
CREATE OR REPLACE PROCEDURE "APRA".add_audit_entry(p_table_name VARCHAR, p_action_name VARCHAR)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO "APRA".audit_log (table_name, action_name) VALUES (p_table_name, p_action_name);
END;
$$;
