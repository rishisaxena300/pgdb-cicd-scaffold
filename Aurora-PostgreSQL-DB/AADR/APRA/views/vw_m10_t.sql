CREATE OR REPLACE VIEW "APRA".vw_m10_t AS
SELECT id, qty, "APRA".fn_m10_calc(qty, 1) AS calc_view
FROM "APRA".m10_t;
