CREATE OR REPLACE PROCEDURE "MAAS".pr_m10_ret_caller()
LANGUAGE plpgsql
AS $$
BEGIN
    PERFORM "MAAS".fn_m10_ret(1);
END;
$$;
