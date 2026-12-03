INSERT INTO "MATS".customer (customer_code, customer_name, city, tier)
SELECT v.code, v.name, v.city, 'STANDARD'
FROM (VALUES ('C001','alice perera','kandy'),('C002','bob silva','galle'),('C003','carol fernando','colombo')) AS v(code, name, city)
WHERE NOT EXISTS (SELECT 1 FROM "MATS".customer c WHERE c.customer_code = v.code);
