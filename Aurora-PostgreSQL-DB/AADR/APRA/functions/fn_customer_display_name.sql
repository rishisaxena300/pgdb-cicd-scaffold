-- LOW case 5 (changed body, same signature): empty city shown as N/A
CREATE OR REPLACE FUNCTION "APRA".fn_customer_display_name(p_name VARCHAR, p_city VARCHAR)
RETURNS VARCHAR
LANGUAGE sql
IMMUTABLE
AS $$ SELECT p_name || ' (' || COALESCE(p_city, 'N/A') || ')' $$;
