-- 创建数据库（DB2中通常使用CREATE DATABASE命令，但实际可能需要使用DB2控制中心或命令行工具）
-- 这里我们假设已经连接到目标数据库

-- 创建包含数值类型的表
CREATE TABLE dbname.numeric_types (
                                      id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                      smallint_col SMALLINT,
                                      int_col INTEGER,
                                      bigint_col BIGINT,
                                      decimal_col DECIMAL(10,2),
                                      numeric_col NUMERIC(8,4),
                                      real_col REAL,
                                      double_col DOUBLE,
                                      decfloat16_col DECFLOAT(16),
                                      decfloat34_col DECFLOAT(34)
);

-- 创建包含字符串类型的表
CREATE TABLE dbname.character_types (
                                        id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                        char_col CHAR(10),
                                        varchar_col VARCHAR(255),
                                        clob_col CLOB(10K),
                                        graphic_col GRAPHIC(10),
                                        vargraphic_col VARGRAPHIC(100),
                                        dbclob_col DBCLOB(10K),
                                        binary_col BINARY(50),
                                        varbinary_col VARBINARY(100),
                                        blob_col BLOB(10M)
);

-- 创建包含日期时间类型的表
CREATE TABLE dbname.datetime_types (
                                       id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                       date_col DATE,
                                       time_col TIME,
                                       timestamp_col TIMESTAMP,
                                       timestamp_tz_col TIMESTAMP WITH TIME ZONE
);

-- 创建包含XML类型的表
CREATE TABLE dbname.xml_types (
                                  id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                  xml_col XML,
                                  json_col CLOB CHECK (json_col IS JSON)
);

-- 创建包含空间数据类型的表（需要安装DB2 Spatial Extender）
CREATE TABLE dbname.spatial_types (
                                      id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                      st_point ST_POINT,
                                      st_linestring ST_LINESTRING,
                                      st_polygon ST_POLYGON,
                                      st_multipoint ST_MULTIPOINT,
                                      st_multilinestring ST_MULTILINESTRING,
                                      st_multipolygon ST_MULTIPOLYGON,
                                      st_geometry ST_GEOMETRY
);

-- 创建包含特殊类型的表
CREATE TABLE dbname.special_types (
                                      id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                      rowid_col ROWID,
                                      uuid_col VARCHAR(36) FOR BIT DATA,
                                      boolean_col BOOLEAN,
                                      cursor_col CURSOR
);

-- 创建包含用户定义类型的表
CREATE DISTINCT TYPE dbname.email_type AS VARCHAR(255) WITH COMPARISONS;
CREATE DISTINCT TYPE dbname.percentage AS DECIMAL(5,2) WITH COMPARISONS;

CREATE TABLE dbname.udt_types (
                                  id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                  email dbname.email_type,
                                  completion dbname.percentage
);

-- 创建包含临时表的表（会话临时表）
DECLARE GLOBAL TEMPORARY TABLE session_temp (
    temp_id INTEGER,
    temp_data VARCHAR(100)
) ON COMMIT PRESERVE ROWS;

-- 创建包含分区表的表（DB2分区表）
CREATE TABLE dbname.partitioned_table (
                                          id INTEGER NOT NULL,
                                          region VARCHAR(20) NOT NULL,
                                          sales DECIMAL(10,2),
                                          sale_date DATE NOT NULL
)
    PARTITION BY RANGE(sale_date) (
    PARTITION q1_2023 STARTING '2023-01-01' ENDING '2023-03-31',
    PARTITION q2_2023 STARTING '2023-04-01' ENDING '2023-06-30',
    PARTITION q3_2023 STARTING '2023-07-01' ENDING '2023-09-30',
    PARTITION q4_2023 STARTING '2023-10-01' ENDING '2023-12-31',
    PARTITION rest STARTING '2024-01-01' ENDING MAXVALUE
);

-- 创建包含大对象选项的表
CREATE TABLE dbname.lob_options (
                                    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                    resume CLOB(10M) NOT LOGGED COMPACT,
                                    photo BLOB(20M) NOT LOGGED COMPACT,
                                    video_file BLOB(1G) NOT LOGGED COMPACT
);

-- 创建包含压缩选项的表
CREATE TABLE dbname.compressed_table (
                                         id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                         description VARCHAR(1000),
                                         data VARCHAR(4000)
) COMPRESS YES;

-- 创建包含时态表的表（系统时间表）
CREATE TABLE dbname.temporal_table (
                                       id INTEGER NOT NULL PRIMARY KEY,
                                       product_name VARCHAR(100) NOT NULL,
                                       price DECIMAL(10,2) NOT NULL,
                                       sys_start TIMESTAMP(12) GENERATED ALWAYS AS ROW BEGIN NOT NULL,
                                       sys_end TIMESTAMP(12) GENERATED ALWAYS AS ROW END NOT NULL,
                                       trans_start TIMESTAMP(12) GENERATED ALWAYS AS TRANSACTION START ID IMPLICITLY HIDDEN,
                                       PERIOD SYSTEM_TIME(sys_start, sys_end)
) WITH SYSTEM VERSIONING;

-- 创建包含序列的表
CREATE SEQUENCE dbname.custom_seq
    START WITH 1000
    INCREMENT BY 5
    MAXVALUE 999999
    NO CYCLE;

CREATE TABLE dbname.sequence_usage (
                                       id INTEGER PRIMARY KEY,
                                       seq_value INTEGER DEFAULT NEXT VALUE FOR dbname.custom_seq
);

-- 创建包含索引组织的表
CREATE TABLE dbname.index_organized (
                                        id INTEGER NOT NULL PRIMARY KEY,
                                        name VARCHAR(100),
                                        value INTEGER
) ORGANIZE BY KEY;

-- 创建包含物化查询表的表
CREATE TABLE dbname.mqt_table (
                                  region VARCHAR(20) NOT NULL,
                                  total_sales DECIMAL(15,2),
                                  sale_count INTEGER
) DATA INITIALLY DEFERRED REFRESH DEFERRED;

-- 创建视图
CREATE VIEW dbname.combined_view AS
SELECT n.id, n.smallint_col, c.varchar_col, d.timestamp_col
FROM dbname.numeric_types n
         JOIN dbname.character_types c ON n.id = c.id
         JOIN dbname.datetime_types d ON n.id = d.id;

-- 创建存储过程插入测试数据
CREATE PROCEDURE dbname.populate_test_data()
    LANGUAGE SQL
BEGIN
    -- 插入数值类型数据
INSERT INTO dbname.numeric_types (smallint_col, int_col, bigint_col, decimal_col, numeric_col, real_col, double_col, decfloat16_col, decfloat34_col)
VALUES (32767, 2147483647, 9223372036854775807, 1234567.89, 1234.5678, 3.40282E+38, 1.7976931348623157E+308, 9.999999999999999E384, 9.999999999999999999999999999999999E6144);

-- 插入字符类型数据
INSERT INTO dbname.character_types (char_col, varchar_col, clob_col, graphic_col, vargraphic_col, dbclob_col, binary_col, varbinary_col, blob_col)
VALUES ('CHAR', 'VARCHAR', '这是一个CLOB字段', G'图形', G'可变图形', '这是一个DBCLOB字段', BX'010203', BX'040506', BX'070809');

-- 插入日期时间数据
INSERT INTO dbname.datetime_types (date_col, time_col, timestamp_col, timestamp_tz_col)
VALUES (CURRENT DATE, CURRENT TIME, CURRENT TIMESTAMP, CURRENT TIMESTAMP);

-- 插入XML数据
INSERT INTO dbname.xml_types (xml_col, json_col)
VALUES (XMLPARSE(DOCUMENT '<root><item id="1"/><item id="2"/></root>'), '{"name":"John", "age":30, "cars":["Ford", "BMW", "Fiat"]}');
END;

-- 执行存储过程填充数据
CALL dbname.populate_test_data();
