CREATE OR REPLACE FUNCTION "MATS".fn_m10_ret(p_a integer)
RETURNS bigint
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN (p_a + 1)::bigint;
END;
$$;
