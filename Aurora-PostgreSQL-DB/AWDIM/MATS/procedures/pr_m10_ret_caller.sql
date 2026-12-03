CREATE OR REPLACE PROCEDURE "MATS".pr_m10_ret_caller()
LANGUAGE plpgsql
AS $$
BEGIN
    PERFORM "MATS".fn_m10_ret(1);
END;
$$;
