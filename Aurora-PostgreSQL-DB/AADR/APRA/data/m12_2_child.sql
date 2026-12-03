INSERT INTO "APRA".m12_2_child (child_id, parent_id, note) VALUES
 (1,1,'c1'),(2,2,'c2')
ON CONFLICT (child_id) DO NOTHING;
