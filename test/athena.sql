-- 创建数据库（如果不存在）
CREATE DATABASE IF NOT EXISTS dbname;

-- 设置当前数据库
USE dbname;

-- 1. 创建包含所有基本数据类型的表（存储在S3的Parquet格式）
CREATE EXTERNAL TABLE dbname.basic_data_types (
    -- 整数类型
    tinyint_col TINYINT COMMENT '1字节整数，范围-128到127',
    smallint_col SMALLINT COMMENT '2字节整数，范围-32768到32767',
    int_col INT COMMENT '4字节整数，范围-2147483648到2147483647',
    bigint_col BIGINT COMMENT '8字节整数，范围-9223372036854775808到9223372036854775807',

    -- 浮点类型
    float_col FLOAT COMMENT '4字节单精度浮点数',
    double_col DOUBLE COMMENT '8字节双精度浮点数',
    decimal_col DECIMAL(10,2) COMMENT '精确数值，10位总精度，2位小数',

    -- 布尔类型
    boolean_col BOOLEAN COMMENT 'TRUE或FALSE',

    -- 字符串类型
    char_col CHAR(10) COMMENT '固定长度字符串',
    varchar_col VARCHAR(255) COMMENT '可变长度字符串',
    string_col STRING COMMENT '不限长度字符串',

    -- 日期时间类型
    date_col DATE COMMENT '日期，格式YYYY-MM-DD',
    timestamp_col TIMESTAMP COMMENT '时间戳，包含日期和时间',

    -- 二进制类型
    binary_col BINARY COMMENT '二进制数据',

    -- 复杂类型
    array_col ARRAY<STRING> COMMENT '字符串数组',
    map_col MAP<STRING, INT> COMMENT '键值对映射',
    struct_col STRUCT<name:STRING, age:INT, address:STRING> COMMENT '结构体'
)
STORED AS PARQUET
LOCATION 's3://your-bucket-name/dbname/basic_data_types/'
TBLPROPERTIES (
    'parquet.compression'='SNAPPY',
    'classification'='parquet'
);

-- 2. 创建JSON数据表（存储在S3的JSON格式）
CREATE EXTERNAL TABLE dbname.json_data (
    id BIGINT,
    document STRING COMMENT '原始JSON字符串',
    json_struct STRUCT<
        name:STRING,
        age:INT,
        address:STRUCT<street:STRING, city:STRING, zip:STRING>,
        phones:ARRAY<STRING>,
        is_active:BOOLEAN
    > COMMENT '解析后的JSON结构',
    metadata MAP<STRING, STRING>
)
ROW FORMAT SERDE 'org.openx.data.jsonserde.JsonSerDe'
WITH SERDEPROPERTIES (
    'ignore.malformed.json' = 'true',
    'mapping' = 'true'
)
STORED AS INPUTFORMAT 'org.apache.hadoop.mapred.TextInputFormat'
OUTPUTFORMAT 'org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat'
LOCATION 's3://your-bucket-name/dbname/json_data/'
TBLPROPERTIES (
    'classification'='json'
);

-- 3. 创建分区表（按日期分区）
CREATE EXTERNAL TABLE dbname.partitioned_data (
    id BIGINT,
    event_name STRING,
    value DOUBLE,
    user_id STRING,
    device_info STRUCT<os:STRING, version:STRING, model:STRING>
)
PARTITIONED BY (dt STRING COMMENT '分区日期，格式YYYY-MM-DD')
STORED AS PARQUET
LOCATION 's3://your-bucket-name/dbname/partitioned_data/'
TBLPROPERTIES (
    'parquet.compression'='GZIP',
    'projection.enabled'='true',
    'projection.dt.type'='date',
    'projection.dt.range'='2023-01-01,NOW',
    'projection.dt.format'='yyyy-MM-dd',
    'projection.dt.interval'='1',
    'projection.dt.interval.unit'='DAYS',
    'storage.location.template'='s3://your-bucket-name/dbname/partitioned_data/dt=${dt}/'
);

-- 4. 创建CSV格式的外部表
CREATE EXTERNAL TABLE dbname.csv_data (
    id INT,
    product_name STRING,
    category STRING,
    price DECIMAL(10,2),
    in_stock BOOLEAN,
    last_updated TIMESTAMP
)
ROW FORMAT DELIMITED
FIELDS TERMINATED BY ','
ESCAPED BY '\\'
LINES TERMINATED BY '\n'
STORED AS TEXTFILE
LOCATION 's3://your-bucket-name/dbname/csv_data/'
TBLPROPERTIES (
    'skip.header.line.count'='1',
    'classification'='csv'
);

-- 5. 创建ORC格式的表（带ZSTD压缩）
CREATE EXTERNAL TABLE dbname.orc_data (
    transaction_id STRING,
    customer_id BIGINT,
    items ARRAY<STRUCT<product_id:STRING, quantity:INT, price:DECIMAL(10,2)>>,
    payment_method STRING,
    transaction_time TIMESTAMP,
    metadata MAP<STRING, STRING>
)
STORED AS ORC
LOCATION 's3://your-bucket-name/dbname/orc_data/'
TBLPROPERTIES (
    'orc.compress'='ZSTD',
    'classification'='orc'
);

-- 6. 创建视图
CREATE VIEW dbname.combined_view AS
SELECT
    b.id,
    b.string_col AS description,
    j.json_struct.name AS user_name,
    p.event_name,
    p.value
FROM
    dbname.basic_data_types b
        JOIN
    dbname.json_data j ON b.id = j.id
        JOIN
    dbname.partitioned_data p ON b.id = p.id;

-- 7. 创建CTAS（Create Table As Select）表
CREATE TABLE dbname.ctas_example
    WITH (
        format = 'PARQUET',
        external_location = 's3://your-bucket-name/dbname/ctas_example/',
        partitioned_by = ARRAY['year']
        ) AS
SELECT
    id,
    event_name,
    value,
    user_id,
    device_info,
    year(date_parse(dt, '%Y-%m-%d')) AS year
FROM
    dbname.partitioned_data
WHERE
    dt >= '2023-01-01';

-- 加载分区数据（MSCK REPAIR TABLE）
MSCK REPAIR TABLE dbname.partitioned_data;

-- 插入测试数据（通过CTAS方式）
INSERT INTO dbname.basic_data_types
SELECT
    1 AS tinyint_col,
    100 AS smallint_col,
    10000 AS int_col,
    1000000000 AS bigint_col,
    3.14 AS float_col,
    3.141592653589793 AS double_col,
    1234.56 AS decimal_col,
    TRUE AS boolean_col,
    'fixed' AS char_col,
    'variable length' AS varchar_col,
    'unlimited length string' AS string_col,
    CURRENT_DATE AS date_col,
    CURRENT_TIMESTAMP AS timestamp_col,
    CAST('binary data' AS BINARY) AS binary_col,
    ARRAY['item1', 'item2', 'item3'] AS array_col,
    MAP('key1', 1, 'key2', 2, 'key3', 3) AS map_col,
    NAMED_STRUCT('name', 'John Doe', 'age', 30, 'address', '123 Main St') AS struct_col
FROM
    (SELECT 1) AS t;

-- 创建临时表（仅当前会话有效）
CREATE TEMPORARY TABLE temp_session_data (
    session_id STRING,
    user_data STRING,
    expires_at TIMESTAMP
);

-- 创建带有Iceberg格式的表（需要Athena引擎版本3）
CREATE TABLE dbname.iceberg_table (
                                      id BIGINT,
                                      data STRING,
                                      created_at TIMESTAMP,
                                      metadata MAP<STRING, STRING>
)
    LOCATION 's3://your-bucket-name/dbname/iceberg_table/'
TBLPROPERTIES (
    'table_type'='ICEBERG',
    'format'='parquet',
    'write_compression'='ZSTD'
);

-- 创建物化视图（Athena引擎版本3+）
CREATE MATERIALIZED VIEW dbname.sales_summary_mv
AS
SELECT
    date_trunc('month', transaction_time) AS month,
    payment_method,
    COUNT(*) AS transaction_count,
    SUM(i.price * i.quantity) AS total_sales
FROM
    dbname.orc_data
    CROSS JOIN
    UNNEST(items) AS t(i)
GROUP BY
    1, 2;

-- 创建UDF（JavaScript函数）
CREATE OR REPLACE FUNCTION dbname.parse_json(json STRING, key STRING)
RETURNS STRING
LANGUAGE JAVASCRIPT AS $$
    try {
        const obj = JSON.parse(JSON);
return obj[key] || null;
} catch (e) {
        return null;
}
$$;

-- 创建存储过程（Athena引擎版本3+）
CREATE OR REPLACE PROCEDURE dbname.cleanup_old_data(days_old INT)
LANGUAGE SQL
AS $$
DELETE FROM dbname.partitioned_data
WHERE date_diff('day', date_parse(dt, '%Y-%m-%d'), current_date) > days_old;
$$;