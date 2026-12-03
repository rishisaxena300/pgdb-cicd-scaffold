CREATE OR REPLACE FUNCTION "MATS".fn_m10_calc(p_a integer)
RETURNS integer
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN p_a * 2;
END;
$$;
