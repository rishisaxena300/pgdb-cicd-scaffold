-- HIGH 18: trigger now fires on insert only (was insert or update)
CREATE TRIGGER trg_customer_normalize
BEFORE INSERT ON "MAAS".customer
FOR EACH ROW EXECUTE FUNCTION "MAAS".fn_customer_normalize();
