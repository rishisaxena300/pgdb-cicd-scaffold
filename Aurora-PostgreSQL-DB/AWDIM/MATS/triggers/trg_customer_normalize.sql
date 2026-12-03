CREATE TRIGGER trg_customer_normalize
BEFORE INSERT OR UPDATE ON "MATS".customer
FOR EACH ROW EXECUTE FUNCTION "MATS".fn_customer_normalize();
