CREATE OR REPLACE PROCEDURE "MATS".add_customer(p_customer_code VARCHAR, p_customer_name VARCHAR, p_email VARCHAR, p_city VARCHAR)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO "MATS".customer (customer_code, customer_name, email, city)
    VALUES (p_customer_code, p_customer_name, p_email, p_city);
END;
$$;
