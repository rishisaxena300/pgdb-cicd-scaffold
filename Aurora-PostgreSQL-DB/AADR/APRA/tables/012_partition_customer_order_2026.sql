CREATE TABLE "APRA".customer_order_2026
    PARTITION OF "APRA".customer_order
    FOR VALUES FROM ('2026-01-01') TO ('2027-01-01');


GRANT SELECT ON TABLE "APRA".customer_order_2026
    TO bach2_db_plan, bach2_db_deploy;


GRANT SELECT ON TABLE "APRA".customer_order_2026 TO bach2_db_plan, bach2_db_deploy;
