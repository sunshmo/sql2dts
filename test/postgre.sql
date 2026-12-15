-- Create the database
CREATE DATABASE dbname;

-- Connect to the database
\c dbname

-- Table with numeric types
CREATE TABLE numeric_types (
                               id SERIAL PRIMARY KEY,
                               small_int_column SMALLINT,
                               integer_column INTEGER,
                               big_int_column BIGINT,
                               decimal_column DECIMAL(10,2),
                               numeric_column NUMERIC(8,4),
                               real_column REAL,
                               double_column DOUBLE PRECISION,
                               serial_column SERIAL,
                               bigserial_column BIGSERIAL
);

-- Table with character types
CREATE TABLE character_types (
                                 id SERIAL PRIMARY KEY,
                                 char_column CHAR(10),
                                 varchar_column VARCHAR(255),
                                 text_column TEXT,
                                 name_column NAME,
                                 bytea_column BYTEA
);

-- Table with date/time types
CREATE TABLE datetime_types (
                                id SERIAL PRIMARY KEY,
                                date_column DATE,
                                time_column TIME,
                                timestamp_column TIMESTAMP,
                                timestamp_tz_column TIMESTAMP WITH TIME ZONE,
                                interval_column INTERVAL,
                                time_tz_column TIME WITH TIME ZONE
);

-- Table with boolean type
CREATE TABLE boolean_types (
                               id SERIAL PRIMARY KEY,
                               boolean_column BOOLEAN,
                               flag BOOLEAN DEFAULT FALSE
);

-- Table with geometric types
CREATE TABLE geometric_types (
                                 id SERIAL PRIMARY KEY,
                                 point_column POINT,
                                 line_column LINE,
                                 lseg_column LSEG,
                                 box_column BOX,
                                 path_column PATH,
                                 polygon_column POLYGON,
                                 circle_column CIRCLE
);

-- Table with network address types
CREATE TABLE network_types (
                               id SERIAL PRIMARY KEY,
                               cidr_column CIDR,
                               inet_column INET,
                               macaddr_column MACADDR,
                               macaddr8_column MACADDR8
);

-- Table with bit string types
CREATE TABLE bitstring_types (
                                 id SERIAL PRIMARY KEY,
                                 bit_column BIT(8),
                                 bit_varying_column BIT VARYING(16)
);

-- Table with text search types
CREATE TABLE textsearch_types (
                                  id SERIAL PRIMARY KEY,
                                  tsvector_column TSVECTOR,
                                  tsquery_column TSQUERY
);

-- Table with UUID type
CREATE TABLE uuid_types (
                            id SERIAL PRIMARY KEY,
                            uuid_column UUID
);

-- Table with XML and JSON types
CREATE TABLE xml_json_types (
                                id SERIAL PRIMARY KEY,
                                xml_column XML,
                                json_column JSON,
                                jsonb_column JSONB
);

-- Table with array types
CREATE TABLE array_types (
                             id SERIAL PRIMARY KEY,
                             int_array INTEGER[],
                             text_array TEXT[],
                             date_array DATE[],
                             nested_array INTEGER[][]
);

-- Table with range types
CREATE TABLE range_types (
                             id SERIAL PRIMARY KEY,
                             int4_range INT4RANGE,
                             int8_range INT8RANGE,
                             num_range NUMRANGE,
                             ts_range TSRANGE,
                             tstz_range TSTZRANGE,
                             date_range DATERANGE
);

-- Table with composite type
CREATE TYPE inventory_item AS (
    name TEXT,
    supplier_id INTEGER,
    price NUMERIC
    );

CREATE TABLE composite_types (
                                 id SERIAL PRIMARY KEY,
                                 item_column INVENTORY_ITEM
);

-- Table with enumerated type
CREATE TYPE mood AS ENUM ('sad', 'ok', 'happy');

CREATE TABLE enum_types (
                            id SERIAL PRIMARY KEY,
                            current_mood MOOD
);

-- Table with money type
CREATE TABLE money_types (
                             id SERIAL PRIMARY KEY,
                             money_column MONEY
);

-- Table with pg_lsn type (used for WAL locations)
CREATE TABLE pg_lsn_types (
                              id SERIAL PRIMARY KEY,
                              lsn_column PG_LSN
);

-- Table with txid_snapshot type
CREATE TABLE txid_snapshot_types (
                                     id SERIAL PRIMARY KEY,
                                     snapshot_column TXID_SNAPSHOT
);
