INSERT INTO "APRA".m12_1_parent (parent_id, name) VALUES
 (1,'P1'),(2,'P2')
ON CONFLICT (parent_id) DO NOTHING;
