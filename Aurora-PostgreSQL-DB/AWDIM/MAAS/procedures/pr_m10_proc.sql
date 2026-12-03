CREATE OR REPLACE PROCEDURE "MAAS".pr_m10_proc(p_a integer, p_b integer)
LANGUAGE plpgsql
AS $$
BEGIN
    PERFORM "MAAS".fn_m10_calc(p_a, p_b);
END;
$$;
