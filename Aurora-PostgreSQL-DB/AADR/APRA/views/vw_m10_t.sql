CREATE OR REPLACE VIEW "APRA".vw_m10_t AS
SELECT id, qty, "APRA".fn_m10_calc(qty) AS calc_view
FROM "APRA".m10_t;
