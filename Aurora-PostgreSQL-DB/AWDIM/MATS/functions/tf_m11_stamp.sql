CREATE OR REPLACE FUNCTION "MATS".tf_m11_stamp()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.updated_by := 'sys';
    RETURN NEW;
END;
$$;
