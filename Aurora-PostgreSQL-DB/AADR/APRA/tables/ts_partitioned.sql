-- TBL-13: Change a normal table to a range-partitioned table
CREATE TABLE "APRA".ts_partitioned (
    transaction_id INTEGER NOT NULL,
    transaction_date DATE NOT NULL,
    description VARCHAR(100),
    PRIMARY KEY (transaction_id, transaction_date)
) PARTITION BY RANGE (transaction_date);
