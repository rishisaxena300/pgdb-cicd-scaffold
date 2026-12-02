CREATE TABLE "APRA".customer_order_2027
    PARTITION OF "APRA".customer_order
    FOR VALUES FROM ('2027-01-01') TO ('2028-01-01');


GRANT SELECT ON TABLE "APRA".customer_order_2027
    TO bach2_db_plan, bach2_db_deploy;


GRANT SELECT ON TABLE "APRA".customer_order_2027 TO bach2_db_plan, bach2_db_deploy;
