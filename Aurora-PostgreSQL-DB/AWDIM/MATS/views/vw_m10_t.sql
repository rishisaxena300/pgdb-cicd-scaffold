CREATE OR REPLACE VIEW "MATS".vw_m10_t AS
SELECT id, qty, "MATS".fn_m10_calc(qty) AS calc_view
FROM "MATS".m10_t;
