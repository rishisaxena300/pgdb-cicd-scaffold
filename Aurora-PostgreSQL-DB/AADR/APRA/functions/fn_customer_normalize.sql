-- HIGH 18: changed so it rewrites saved values differently (name upper case, city first letters capital). Email line removed with the column.
CREATE OR REPLACE FUNCTION "APRA".fn_customer_normalize()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.customer_name := UPPER(TRIM(NEW.customer_name));
    NEW.city          := INITCAP(TRIM(NEW.city));
    RETURN NEW;
END;
$$;
