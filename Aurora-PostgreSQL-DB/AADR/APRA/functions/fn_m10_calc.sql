CREATE OR REPLACE FUNCTION "APRA".fn_m10_calc(p_a integer, p_b integer)
RETURNS integer
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN p_a * 2 + p_b;
END;
$$;
