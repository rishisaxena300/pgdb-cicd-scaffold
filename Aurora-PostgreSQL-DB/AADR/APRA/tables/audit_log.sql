-- LOW case 1: new table
CREATE TABLE "APRA".audit_log (
    audit_id     BIGSERIAL,
    table_name   VARCHAR(100) NOT NULL,
    action_name  VARCHAR(30)  NOT NULL,
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_audit_log PRIMARY KEY (audit_id)
);
