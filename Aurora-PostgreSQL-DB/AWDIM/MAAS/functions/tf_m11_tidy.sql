CREATE OR REPLACE FUNCTION "MAAS".tf_m11_tidy()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.name := LOWER(TRIM(NEW.name));
    RETURN NEW;
END;
$$;
