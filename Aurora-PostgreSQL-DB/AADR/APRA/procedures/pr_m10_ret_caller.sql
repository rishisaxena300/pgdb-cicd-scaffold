CREATE OR REPLACE PROCEDURE "APRA".pr_m10_ret_caller()
LANGUAGE plpgsql
AS $$
BEGIN
    PERFORM "APRA".fn_m10_ret(1);
END;
$$;
