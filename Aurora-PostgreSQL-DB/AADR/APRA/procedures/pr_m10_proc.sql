CREATE OR REPLACE PROCEDURE "APRA".pr_m10_proc(p_a integer, p_b integer)
LANGUAGE plpgsql
AS $$
BEGIN
    PERFORM "APRA".fn_m10_calc(p_a, p_b);
END;
$$;
