-- CAD-13: Add a CITEXT column
CREATE TABLE "APRA".ca_citext_add (
    id INTEGER PRIMARY KEY,
    description VARCHAR(100),
    case_insensitive_text CITEXT
);
