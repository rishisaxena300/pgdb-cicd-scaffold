CREATE OR REPLACE FUNCTION "MAAS".tf_m11_stamp()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.updated_by := 'sys';
    RETURN NEW;
END;
$$;
