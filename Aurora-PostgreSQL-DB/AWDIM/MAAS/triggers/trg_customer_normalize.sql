CREATE TRIGGER trg_customer_normalize
BEFORE INSERT OR UPDATE ON "MAAS".customer
FOR EACH ROW EXECUTE FUNCTION "MAAS".fn_customer_normalize();
