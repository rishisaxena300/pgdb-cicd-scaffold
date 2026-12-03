CREATE OR REPLACE VIEW "MATS".vw_m10_t AS
SELECT id, qty, "MATS".fn_m10_calc(qty, 1) AS calc_view
FROM "MATS".m10_t;
