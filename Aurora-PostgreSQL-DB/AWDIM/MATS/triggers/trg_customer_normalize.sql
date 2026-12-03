-- HIGH 18: trigger now fires on insert only (was insert or update)
CREATE TRIGGER trg_customer_normalize
BEFORE INSERT ON "MATS".customer
FOR EACH ROW EXECUTE FUNCTION "MATS".fn_customer_normalize();
