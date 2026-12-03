INSERT INTO "MATS".m12_ref (code, descr) VALUES
 ('A','Alpha'),('B','Beta')
ON CONFLICT (code) DO UPDATE SET descr = EXCLUDED.descr;
