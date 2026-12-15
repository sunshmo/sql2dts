-- Oracle SQL script to create tables with all data types
-- Connect to your Oracle database before running this script

-- Create a tablespace (optional)
CREATE TABLESPACE dbname_ts
DATAFILE 'dbname.dbf' SIZE 100M AUTOEXTEND ON;

-- Create the user/schema
CREATE USER dbname IDENTIFIED BY your_password
DEFAULT TABLESPACE dbname_ts
QUOTA UNLIMITED ON dbname_ts;

-- Grant necessary privileges
GRANT CONNECT, RESOURCE, CREATE VIEW TO dbname;

-- Connect as the new user
CONNECT dbname/your_password;

-- Table with numeric data types
CREATE TABLE numeric_types (
                               num_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                               small_int NUMBER(5),  -- Equivalent to SMALLINT
                               integer_col INTEGER,  -- Same as NUMBER(38)
                               big_int NUMBER(19),   -- Equivalent to BIGINT
                               decimal_col DECIMAL(10,2),
                               numeric_col NUMERIC(8,4),
                               float_col FLOAT(10),
                               real_col REAL,        -- FLOAT(63)
                               double_col DOUBLE PRECISION,
                               binary_float BINARY_FLOAT,
                               binary_double BINARY_DOUBLE
);

-- Table with character data types
CREATE TABLE character_types (
                                 char_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                 char_col CHAR(10),
                                 varchar_col VARCHAR2(100),
                                 varchar2_col VARCHAR2(255),
                                 nchar_col NCHAR(10),
                                 nvarchar_col NVARCHAR2(100),
                                 long_col LONG,
                                 clob_col CLOB,
                                 nclob_col NCLOB
);

-- Table with date/time data types
CREATE TABLE datetime_types (
                                date_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                date_col DATE,
                                timestamp_col TIMESTAMP,
                                timestamp_tz TIMESTAMP WITH TIME ZONE,
                                timestamp_ltz TIMESTAMP WITH LOCAL TIME ZONE,
                                interval_ym INTERVAL YEAR TO MONTH,
                                interval_ds INTERVAL DAY TO SECOND
);

-- Table with binary/large object data types
CREATE TABLE binary_types (
                              binary_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                              raw_col RAW(2000),
                              long_raw LONG RAW,
                              blob_col BLOB,
                              bfile_col BFILE
);

-- Table with ROWID and UROWID types
CREATE TABLE rowid_types (
                             rowid_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                             rowid_col ROWID,
                             urowid_col UROWID
);

-- Table with XML and JSON types
CREATE TABLE xml_json_types (
                                xml_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                xml_col XMLTYPE,
                                json_col JSON
);

-- Table with spatial data types (Oracle Spatial)
CREATE TABLE spatial_types (
                               spatial_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                               sdo_geometry SDO_GEOMETRY,
                               sdo_point SDO_POINT_TYPE,
                               sdo_elem_info SDO_ELEM_INFO_ARRAY,
                               sdo_ordinates SDO_ORDINATE_ARRAY
);

-- Table with object types (requires type creation first)
CREATE OR REPLACE TYPE address_type AS OBJECT (
    street VARCHAR2(100),
    city VARCHAR2(50),
    state VARCHAR2(2),
    zip VARCHAR2(10)
);
/

CREATE TABLE object_types (
                              obj_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                              address_col ADDRESS_TYPE,
                              created_date DATE DEFAULT SYSDATE
);

-- Table with nested tables (requires type creation first)
CREATE OR REPLACE TYPE phone_list_type AS TABLE OF VARCHAR2(20);
/

CREATE TABLE nested_table_types (
                                    cust_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                    cust_name VARCHAR2(100),
                                    phones PHONE_LIST_TYPE
) NESTED TABLE phones STORE AS phone_list_table;

-- Table with varray types (requires type creation first)
CREATE OR REPLACE TYPE score_array_type AS VARRAY(10) OF NUMBER;
/

CREATE TABLE varray_types (
                              student_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                              student_name VARCHAR2(100),
                              test_scores SCORE_ARRAY_TYPE
);

-- Table with partitioning example
CREATE TABLE partitioned_data (
                                  trans_id NUMBER GENERATED ALWAYS AS IDENTITY,
                                  trans_date DATE,
                                  amount NUMBER(10,2),
                                  region VARCHAR2(20),
                                  CONSTRAINT pk_partitioned PRIMARY KEY (trans_id, trans_date)
)
    PARTITION BY RANGE (trans_date) (
    PARTITION p_2022 VALUES LESS THAN (TO_DATE('2023-01-01', 'YYYY-MM-DD')),
    PARTITION p_2023 VALUES LESS THAN (TO_DATE('2024-01-01', 'YYYY-MM-DD')),
    PARTITION p_future VALUES LESS THAN (MAXVALUE)
);

-- Table with external file reference
CREATE TABLE external_table (
                                id NUMBER,
                                name VARCHAR2(100),
                                value NUMBER
)
    ORGANIZATION EXTERNAL (
    TYPE ORACLE_LOADER
    DEFAULT DIRECTORY ext_dir
    ACCESS PARAMETERS (
        RECORDS DELIMITED BY NEWLINE
        FIELDS TERMINATED BY ','
        MISSING FIELD VALUES ARE NULL
    )
    LOCATION ('external_data.csv')
)
REJECT LIMIT UNLIMITED;

-- Create a view
CREATE VIEW type_summary AS
SELECT
    table_name,
    column_name,
    data_type,
    data_length,
    data_precision,
    data_scale
FROM
    user_tab_columns
ORDER BY
    table_name, column_id;

-- Create a materialized view
CREATE MATERIALIZED VIEW mv_type_counts
REFRESH COMPLETE ON DEMAND
AS
SELECT
    data_type,
    COUNT(*) as type_count
FROM
    user_tab_columns
GROUP BY
    data_type;

-- Create a sequence for custom ID generation
CREATE SEQUENCE custom_seq
    START WITH 1000
    INCREMENT BY 5
    MAXVALUE 999999
    NOCYCLE;

-- Create a synonym
CREATE SYNONYM num_types FOR numeric_types;

-- Create a package with procedures/functions
CREATE OR REPLACE PACKAGE dbname_utilities AS
    PROCEDURE reset_sequences;
    FUNCTION get_type_count(p_type VARCHAR2) RETURN NUMBER;
END dbname_utilities;
/

CREATE OR REPLACE PACKAGE BODY dbname_utilities AS
    PROCEDURE reset_sequences IS
BEGIN
EXECUTE IMMEDIATE 'ALTER SEQUENCE custom_seq RESTART START WITH 1000';
END;

    FUNCTION get_type_count(p_type VARCHAR2) RETURN NUMBER IS
        v_count NUMBER;
BEGIN
SELECT COUNT(*) INTO v_count
FROM user_tab_columns
WHERE data_type = p_type;

RETURN v_count;
END;
END dbname_utilities;
/