-- LOW case 6: new trigger function
CREATE OR REPLACE FUNCTION "APRA".fn_customer_set_updated()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.updated_date := CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$;
