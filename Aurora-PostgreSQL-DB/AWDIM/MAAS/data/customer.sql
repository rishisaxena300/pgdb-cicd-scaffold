INSERT INTO "MAAS".customer (customer_code, customer_name, email, city) VALUES
 ('C001', 'alice perera', 'ALICE@EXAMPLE.COM', 'kandy'),
 ('C002', 'bob silva',    'bob@example.com',   'galle'),
 ('C003', 'carol fernando','carol@example.com','colombo')
ON CONFLICT DO NOTHING;
