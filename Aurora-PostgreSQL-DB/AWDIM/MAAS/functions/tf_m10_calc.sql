CREATE OR REPLACE FUNCTION "MAAS".tf_m10_calc()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.calc := "MAAS".fn_m10_calc(NEW.qty, 1);
    RETURN NEW;
END;
$$;
