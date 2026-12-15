-- SQLite database creation script for dbname
-- SQLite uses type affinity rather than strict data types

-- Table with various numeric types
CREATE TABLE numeric_types (
                               id INTEGER PRIMARY KEY AUTOINCREMENT,
                               integer_column INTEGER,      -- Integer type (1, 2, 3, 4, 6, or 8 bytes)
                               real_column REAL,            -- Floating point number (8-byte IEEE float)
                               numeric_column NUMERIC,      -- Numeric type (stored as INTEGER or REAL)
                               boolean_column BOOLEAN,      -- Boolean (stored as INTEGER 0 or 1)
                               decimal_column DECIMAL(10,2) -- Decimal (stored as TEXT, REAL, or INTEGER)
);

-- Table with text types
CREATE TABLE text_types (
                            id INTEGER PRIMARY KEY AUTOINCREMENT,
                            text_column TEXT,            -- Text string (no length limit)
                            varchar_column VARCHAR(255), -- Variable length string
                            char_column CHAR(10),       -- Fixed length string
                            clob_column CLOB,           -- Character large object
                            name_column NAME            -- Name type (treated as TEXT)
);

-- Table with binary data
CREATE TABLE blob_types (
                            id INTEGER PRIMARY KEY AUTOINCREMENT,
                            blob_column BLOB,           -- Binary large object
                            bytea_column BYTEA          -- Alternative name for BLOB
);

-- Table with date/time types
CREATE TABLE datetime_types (
                                id INTEGER PRIMARY KEY AUTOINCREMENT,
                                date_column DATE,           -- Date (stored as TEXT, REAL, or INTEGER)
                                time_column TIME,           -- Time (stored as TEXT, REAL, or INTEGER)
                                datetime_column DATETIME,   -- DateTime (stored as TEXT, REAL, or INTEGER)
                                timestamp_column TIMESTAMP  -- Timestamp (stored as TEXT, REAL, or INTEGER)
);

-- Table demonstrating type affinity behavior
CREATE TABLE type_affinity_demo (
                                    id INTEGER PRIMARY KEY AUTOINCREMENT,
                                    any_data_column,             -- No type specified = no affinity
                                    numeric_affinity NUMERIC,    -- NUMERIC affinity
                                    integer_affinity INTEGER,    -- INTEGER affinity
                                    real_affinity REAL,          -- REAL affinity
                                    text_affinity TEXT,          -- TEXT affinity
                                    blob_affinity BLOB           -- BLOB affinity
);

-- Table with foreign key example
CREATE TABLE customers (
                           customer_id INTEGER PRIMARY KEY AUTOINCREMENT,
                           name TEXT NOT NULL,
                           email TEXT UNIQUE,
                           created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE orders (
                        order_id INTEGER PRIMARY KEY AUTOINCREMENT,
                        customer_id INTEGER,
                        order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
                        total_amount REAL,
                        notes TEXT,
                        FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- Table with various constraints
CREATE TABLE constrained_types (
                                   id INTEGER PRIMARY KEY AUTOINCREMENT,
                                   unique_text TEXT UNIQUE,
                                   not_null_text TEXT NOT NULL,
                                   default_number INTEGER DEFAULT 0,
                                   check_positive REAL CHECK (check_positive > 0),
                                   collate_text TEXT COLLATE NOCASE
);

-- Table with generated column
CREATE TABLE generated_columns (
                                   id INTEGER PRIMARY KEY AUTOINCREMENT,
                                   width REAL,
                                   height REAL,
                                   area REAL GENERATED ALWAYS AS (width * height) STORED
);

-- Table with rowid behavior
CREATE TABLE rowid_behavior (
    -- No primary key specified, will use rowid
                                description TEXT,
                                value REAL
);
