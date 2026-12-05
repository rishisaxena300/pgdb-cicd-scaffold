-- CAD-14: Add TIMESTAMPTZ with DEFAULT now()
CREATE TABLE "APRA".ca_timestamptz_add (
    id INTEGER PRIMARY KEY,
    description VARCHAR(100),
    event_timestamp TIMESTAMPTZ DEFAULT now()
);
