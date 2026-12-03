-- HIGH 18: trigger now fires on insert only (was insert or update)
CREATE TRIGGER trg_customer_normalize
BEFORE INSERT ON "APRA".customer
FOR EACH ROW EXECUTE FUNCTION "APRA".fn_customer_normalize();
