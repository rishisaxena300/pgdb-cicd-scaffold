CREATE OR REPLACE VIEW "MAAS".vw_m10_t AS
SELECT id, qty, "MAAS".fn_m10_calc(qty, 1) AS calc_view
FROM "MAAS".m10_t;
