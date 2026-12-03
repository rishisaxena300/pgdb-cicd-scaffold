CREATE OR REPLACE FUNCTION "APRA".tf_m10_calc()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.calc := "APRA".fn_m10_calc(NEW.qty);
    RETURN NEW;
END;
$$;
