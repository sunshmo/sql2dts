-- 创建内存数据库（DuckDB默认）
-- 或者持久化数据库：CREATE DATABASE 'path/to/dbname.db';
-- ATTACH 'path/to/dbname.db' AS dbname (PERSISTENT);

-- 1. 基本表创建方式（包含所有DuckDB数据类型）
CREATE TABLE dbname.basic_table (
    -- 数值类型
                                    id BIGINT PRIMARY KEY,
                                    tiny_int TINYINT,            -- 1字节整数(-128~127)
                                    small_int SMALLINT,          -- 2字节整数(-32768~32767)
                                    integer_int INTEGER,         -- 4字节整数(-2147483648~2147483647)
                                    big_int BIGINT,              -- 8字节整数(-9223372036854775808~9223372036854775807)
                                    huge_int HUGEINT,            -- 16字节整数
                                    utiny_int UTINYINT,          -- 1字节无符号整数(0~255)
                                    usmall_int USMALLINT,        -- 2字节无符号整数(0~65535)
                                    uinteger_int UINTEGER,       -- 4字节无符号整数(0~4294967295)
                                    ubig_int UBIGINT,            -- 8字节无符号整数(0~18446744073709551615)
                                    float_32 FLOAT,              -- 4字节浮点数(同REAL)
                                    float_64 DOUBLE,             -- 8字节浮点数
                                    decimal_num DECIMAL(10,2),   -- 精确小数(10,2)

    -- 文本类型
                                    varchar_col VARCHAR(255),    -- 变长字符串
                                    char_col CHAR(10),           -- 定长字符串
                                    text_col TEXT,               -- 不限长度文本

    -- 二进制类型
                                    blob_col BLOB,               -- 二进制数据
                                    bit_col BIT,                 -- 位字符串

    -- 布尔类型
                                    bool_col BOOLEAN,

    -- 日期时间类型
                                    date_col DATE,
                                    time_col TIME,
                                    timestamp_col TIMESTAMP,
                                    timestamp_s_col TIMESTAMP_S, -- 秒级时间戳
                                    timestamp_ms_col TIMESTAMP_MS, -- 毫秒级时间戳
                                    timestamp_ns_col TIMESTAMP_NS, -- 纳秒级时间戳
                                    interval_col INTERVAL,

    -- 特殊类型
                                    uuid_col UUID,
                                    json_col JSON,

    -- 空间类型（需要加载空间扩展）
                                    point_col POINT,
                                    linestring_col LINESTRING,
                                    polygon_col POLYGON,

    -- 列表类型
                                    int_list INT[],              -- 整数数组
                                    text_list TEXT[],            -- 文本数组
                                    nested_list INT[][],         -- 嵌套数组

    -- 结构体类型
                                    struct_col STRUCT(
        name VARCHAR(100),
        age INT,
        address STRUCT(
            street VARCHAR(100),
            city VARCHAR(50)
        )
    ),

    -- 计算列
                                    computed_col AS (integer_int * 2) STORED,

    -- 约束
                                    CONSTRAINT unique_constraint UNIQUE (varchar_col),
                                    CONSTRAINT check_constraint CHECK (float_32 > 0)
);

-- 2. 创建临时表
CREATE TEMP TABLE temp_table (
    id INTEGER,
    data TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 3. CTAS (CREATE TABLE AS SELECT) 方式
CREATE TABLE dbname.ctas_table AS
SELECT
    id,
    varchar_col,
    date_col,
    json_col::STRUCT(id INT, name VARCHAR) AS customer_info
FROM dbname.basic_table
WHERE bool_col = TRUE;

-- 4. 创建视图
CREATE VIEW dbname.example_view AS
SELECT
    id,
    varchar_col,
    EXTRACT(YEAR FROM date_col) AS year,
    json_col->>'name' AS customer_name
FROM dbname.basic_table;

-- 5. 创建物化视图
CREATE TABLE dbname.materialized_view AS
SELECT
    date_col,
    COUNT(*) AS row_count,
    AVG(float_32) AS avg_value
FROM dbname.basic_table
GROUP BY date_col;

-- 6. 从CSV文件创建表
CREATE TABLE dbname.csv_import AS
SELECT * FROM read_csv(
        'path/to/file.csv',
        header = true,
        columns = {
            'id': 'INTEGER',
        'name': 'VARCHAR',
        'value': 'FLOAT'
    },
    auto_detect = true
);

-- 7. 从Parquet文件创建表
CREATE TABLE dbname.parquet_import AS
SELECT * FROM read_parquet('path/to/file.parquet');

-- 8. 从JSON文件创建表
CREATE TABLE dbname.json_import AS
SELECT * FROM read_json(
        'path/to/file.json',
        auto_detect = true,
        json_format = 'array_of_records'
              );

-- 9. 创建内存表（不持久化）
CREATE TABLE dbname.memory_table (
                                     id INTEGER,
                                     data TEXT
) ON COMMIT PRESERVE ROWS;

-- 10. 创建外部表（连接到PostgreSQL）
CREATE TABLE dbname.pg_table
    FROM postgres_scan(
                          'host=localhost dbname=mydb user=myuser password=mypassword',
                          'schema_name',
                          'table_name'
);

-- 11. 创建分区表（按值分区）
CREATE TABLE dbname.partitioned_table (
                                          id INTEGER,
                                          region VARCHAR,
                                          value DOUBLE,
                                          event_date DATE
) PARTITION BY (region, event_date);

-- 12. 创建带索引的表（DuckDB自动管理索引）
-- 注意：DuckDB自动创建索引，无需显式创建

-- 13. 创建序列
CREATE SEQUENCE dbname.my_sequence START 1 INCREMENT 1;

-- 14. 创建宏（函数）
CREATE MACRO dbname.calculate_discount(price, rate) AS price * (1 - rate);

-- 插入数据示例
INSERT INTO dbname.basic_table VALUES (
                                          1,                                  -- id
                                          127, -32768, -2147483648, -9223372036854775808,  -- 整数
                                          170141183460469231731687303715884105727,          -- hugeint
                                          255, 65535, 4294967295, 18446744073709551615,    -- 无符号整数
                                          3.4028235e38, 1.7976931348623157e308, 9999.99,   -- 浮点和小数
                                          '变长字符串', '定长', '长文本数据',              -- 文本
                                          '\xAA55AA55', '101010',                           -- 二进制
                                          TRUE,                                             -- 布尔
                                          CURRENT_DATE, CURRENT_TIME, CURRENT_TIMESTAMP,    -- 日期时间
                                          CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, -- 不同精度时间戳
                                          INTERVAL '1' DAY,                                 -- 间隔
                                          'a0eebc99-9c0b-4ef8-bb6d-6bb9bd380a11',          -- UUID
                                          '{"id": 1, "name": "John", "active": true}',      -- JSON
                                          point(12.34, 56.78),                             -- 点
                                          linestring(point(0, 0), point(1, 1)),            -- 线
                                          polygon(linestring(point(0, 0), point(1, 0), point(1, 1), point(0, 1), point(0, 0)), -- 多边形
                                              [1, 2, 3, 4, 5],                                 -- 整数数组
                                              ['a', 'b', 'c'],                                 -- 文本数组
                                              [[1, 2], [3, 4]],                                -- 嵌套数组
                                              {'name': 'Alice', 'age': 30, 'address': {'street': 'Main St', 'city': 'Metropolis'}} -- 结构体
);

-- 批量插入数据
INSERT INTO dbname.basic_table
SELECT
    row_number() OVER () AS id,
        (random() * 100)::TINYINT AS tiny_int,
        (random() * 1000)::SMALLINT AS small_int,
        (random() * 1000000)::INTEGER AS integer_int,
        (random() * 100000000000)::BIGINT AS big_int,
        (random() * 1000000000000000000)::HUGEINT AS huge_int,
        (random() * 200)::UTINYINT AS utiny_int,
        (random() * 60000)::USMALLINT AS usmall_int,
        (random() * 4000000000)::UINTEGER AS uinteger_int,
        (random() * 18000000000000000000)::UBIGINT AS ubig_int,
        random() * 1000 AS float_32,
    random() * 1000 AS float_64,
    (random() * 10000)::DECIMAL(10,2) AS decimal_num,
        'Item ' || generate_series AS varchar_col,
    'Fixed' AS char_col,
    'Long text data ' || generate_series AS text_col,
    '\xAA55AA55' AS blob_col,
    '101010' AS bit_col,
    (random() > 0.5) AS bool_col,
    CURRENT_DATE - (random() * 365)::INTEGER AS date_col,
                CURRENT_TIME AS time_col,
    CURRENT_TIMESTAMP AS timestamp_col,
    CURRENT_TIMESTAMP AS timestamp_s_col,
    CURRENT_TIMESTAMP AS timestamp_ms_col,
    CURRENT_TIMESTAMP AS timestamp_ns_col,
    INTERVAL '1' DAY * (random() * 30)::INTEGER AS interval_col,
        uuid() AS uuid_col,
    json_object('id', generate_series, 'name', 'Item ' || generate_series, 'value', random() * 100) AS json_col,
    point(random() * 180 - 90, random() * 360 - 180) AS point_col,
    linestring(
            point(random() * 180 - 90, random() * 360 - 180),
            point(random() * 180 - 90, random() * 360 - 180)
    ) AS linestring_col,
    polygon(linestring(
            point(random() * 10, random() * 10),
            point(random() * 10 + 10, random() * 10),
            point(random() * 10 + 10, random() * 10 + 10),
            point(random() * 10, random() * 10 + 10),
            point(random() * 10, random() * 10)
            )) AS polygon_col,
    [(random() * 100)::INTEGER, (random() * 100)::INTEGER, (random() * 100)::INTEGER] AS int_list,
    ['A', 'B', 'C'] AS text_list,
    [[1, 2], [3, 4]] AS nested_list,
    {'name': 'User ' || generate_series, 'age': (random() * 50 + 18)::INTEGER, 'address': {'street': 'Street ' || generate_series, 'city': 'City'}} AS struct_col
FROM generate_series(1, 1000);

-- 从CSV文件加载数据
COPY dbname.basic_table FROM 'path/to/file.csv' (HEADER true, DELIMITER ',');

-- 从Parquet文件加载数据
COPY dbname.basic_table FROM 'path/to/file.parquet' (FORMAT 'parquet');

-- 修改表结构
ALTER TABLE dbname.basic_table
    ADD COLUMN new_column VARCHAR(100) DEFAULT 'default_value';

ALTER TABLE dbname.basic_table
DROP COLUMN deprecated_column;

ALTER TABLE dbname.basic_table
    RENAME COLUMN old_name TO new_name;

-- 创建索引（DuckDB自动创建，但可以优化查询）
PRAGMA create_index('basic_table', 'varchar_col');

-- 创建函数
CREATE FUNCTION dbname.double_value(x INTEGER)
    RETURNS INTEGER
AS $$ SELECT x * 2 $$;

-- 创建宏
CREATE MACRO dbname.calculate_tax(price, rate) AS price * rate;

-- 导出数据到CSV
COPY dbname.basic_table TO 'output.csv' (HEADER true, DELIMITER ',');

-- 导出数据到Parquet
COPY dbname.basic_table TO 'output.parquet' (FORMAT 'parquet');

-- 删除表
DROP TABLE IF EXISTS dbname.temp_table;

-- 删除视图
DROP VIEW IF EXISTS dbname.example_view;

-- 删除序列
DROP SEQUENCE IF EXISTS dbname.my_sequence;

-- 删除数据库
-- 对于内存数据库，直接退出即可
-- 对于持久化数据库：DETACH dbname;