CREATE TRIGGER trg_customer_normalize
BEFORE INSERT OR UPDATE ON "APRA".customer
FOR EACH ROW EXECUTE FUNCTION "APRA".fn_customer_normalize();
