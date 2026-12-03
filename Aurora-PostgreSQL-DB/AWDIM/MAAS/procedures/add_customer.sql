-- HIGH 15: email input removed with the column (new input list).  HIGH 20: sets tier.
CREATE OR REPLACE PROCEDURE "MAAS".add_customer(p_customer_code VARCHAR, p_customer_name VARCHAR, p_city VARCHAR)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO "MAAS".customer (customer_code, customer_name, city, tier)
    VALUES (p_customer_code, p_customer_name, p_city, 'STANDARD');
END;
$$;
