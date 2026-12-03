CREATE OR REPLACE FUNCTION "MATS".tf_m10_calc()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.calc := "MATS".fn_m10_calc(NEW.qty, 1);
    RETURN NEW;
END;
$$;
