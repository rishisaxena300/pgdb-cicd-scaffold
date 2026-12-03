-- HIGH 20: re-runnable backfill. Safe to run again: only touches rows still empty.
UPDATE "APRA".customer SET tier = 'STANDARD' WHERE tier IS NULL;
