CREATE OR REPLACE FUNCTION "MATS".fn_customer_normalize()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.customer_name := INITCAP(TRIM(NEW.customer_name));
    NEW.email         := LOWER(TRIM(NEW.email));
    NEW.city          := UPPER(TRIM(NEW.city));
    RETURN NEW;
END;
$$;
