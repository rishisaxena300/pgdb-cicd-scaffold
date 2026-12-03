INSERT INTO "APRA".m12_nopk (code, descr)
SELECT v.code, v.descr FROM (VALUES ('A','Alpha'),('B','Beta')) AS v(code, descr)
WHERE NOT EXISTS (SELECT 1 FROM "APRA".m12_nopk t WHERE t.code = v.code);
