-- DEF-08: Add expression default
CREATE TABLE "APRA".nd_expression_default (
    id INTEGER PRIMARY KEY,
    code VARCHAR(50) DEFAULT (lower('X') || '-' || 'Y')
);
