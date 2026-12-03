CREATE OR REPLACE FUNCTION "APRA".tf_m11_tidy()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.name := TRIM(NEW.name);
    RETURN NEW;
END;
$$;
