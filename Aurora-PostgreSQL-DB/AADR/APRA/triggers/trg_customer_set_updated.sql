-- LOW case 6: new trigger
CREATE TRIGGER trg_customer_set_updated
BEFORE UPDATE ON "APRA".customer
FOR EACH ROW EXECUTE FUNCTION "APRA".fn_customer_set_updated();
