CREATE OR REPLACE FUNCTION "MATS".fn_customer_display_name(p_name VARCHAR, p_city VARCHAR)
RETURNS VARCHAR
LANGUAGE sql
IMMUTABLE
AS $$ SELECT p_name || ' (' || p_city || ')' $$;
