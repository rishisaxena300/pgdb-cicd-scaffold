CREATE OR REPLACE FUNCTION "MATS".tf_m11_tidy()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.name := LOWER(TRIM(NEW.name));
    RETURN NEW;
END;
$$;
