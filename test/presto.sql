-- 创建数据库（Presto中通常使用Catalog.Schema结构）
CREATE SCHEMA IF NOT EXISTS hive.dbname
    WITH (location = 's3://my-bucket/dbname/')
    COMMENT = '包含所有Presto数据类型的示例数据库';

USE hive.dbname;

-- 1. 基本表创建方式（包含所有Presto数据类型）
CREATE TABLE dbname.basic_table (
    -- 整数类型
                                    tinyint_col TINYINT COMMENT '1字节整数(-128~127)',
                                    smallint_col SMALLINT COMMENT '2字节整数(-32768~32767)',
                                    integer_col INTEGER COMMENT '4字节整数(-2147483648~2147483647)',
                                    bigint_col BIGINT COMMENT '8字节整数(-9223372036854775808~9223372036854775807)',

    -- 浮点类型
                                    real_col REAL COMMENT '4字节单精度浮点数',
                                    double_col DOUBLE COMMENT '8字节双精度浮点数',
                                    decimal_col DECIMAL(10,2) COMMENT '精确小数(10,2)',

    -- 布尔类型
                                    boolean_col BOOLEAN COMMENT 'TRUE/FALSE',

    -- 字符串类型
                                    varchar_col VARCHAR(255) COMMENT '变长字符串(最大65535)',
                                    char_col CHAR(10) COMMENT '定长字符串',
                                    varbinary_col VARBINARY COMMENT '变长二进制数据',
                                    json_col JSON COMMENT 'JSON数据',

    -- 日期时间类型
                                    date_col DATE COMMENT '日期',
                                    time_col TIME COMMENT '时间(只含时间)',
                                    timestamp_col TIMESTAMP COMMENT '时间戳(不含时区)',
                                    timestamp_with_timezone_col TIMESTAMP WITH TIME ZONE COMMENT '带时区时间戳',
                                    interval_year_to_month_col INTERVAL YEAR TO MONTH COMMENT '年月间隔',
                                    interval_day_to_second_col INTERVAL DAY TO SECOND COMMENT '日时间隔',

    -- 复杂类型
                                    array_col ARRAY<VARCHAR> COMMENT '字符串数组',
                                    map_col MAP<VARCHAR, INTEGER> COMMENT '字符串到整数的映射',
                                    row_col ROW(name VARCHAR, age INTEGER, address ROW(street VARCHAR, city VARCHAR)) COMMENT '行类型',

    -- IP类型
                                    ipaddress_col IPADDRESS COMMENT 'IP地址',

    -- UUID类型
                                    uuid_col UUID COMMENT 'UUID',

    -- 地理空间类型（需要加载地理空间插件）
    -- point_col GEOMETRY COMMENT '点',
    -- linestring_col GEOMETRY COMMENT '线',
    -- polygon_col GEOMETRY COMMENT '多边形',

    -- 分区列（实际分区需要在Hive中定义）
                                    dt VARCHAR COMMENT '分区列'
)
    COMMENT '包含所有Presto数据类型的表'
WITH (
    format = 'ORC',
    partitioned_by = ARRAY['dt'],
    external_location = 's3://my-bucket/dbname/basic_table/'
);

-- 2. 创建Hive外部表
CREATE TABLE dbname.hive_external_table (
                                            id BIGINT,
                                            name VARCHAR,
                                            value DOUBLE,
                                            category VARCHAR
)
    WITH (
        format = 'PARQUET',
        external_location = 's3://my-bucket/dbname/hive_external_table/'
        );

-- 3. 创建CTAS (CREATE TABLE AS SELECT) 表
CREATE TABLE dbname.ctas_table
    WITH (
        format = 'PARQUET',
        partitioned_by = ARRAY['category']
        ) AS
SELECT
    id,
    name,
    value,
    CASE
        WHEN value > 1000 THEN 'high'
        WHEN value > 100 THEN 'medium'
        ELSE 'low'
        END AS category
FROM dbname.hive_external_table;

-- 4. 创建内存表（临时表）
CREATE TABLE dbname.memory_table AS
SELECT * FROM (
                  VALUES
                      (1, 'Item A', 123.45),
                      (2, 'Item B', 678.90),
                      (3, 'Item C', 456.78)
              ) AS t (id, name, value);

-- 5. 创建视图
CREATE VIEW dbname.example_view AS
SELECT
    id,
    name,
    value,
    date_col,
    EXTRACT(YEAR FROM date_col) AS year
FROM dbname.basic_table
WHERE value > 100;

-- 6. 创建临时视图
CREATE TEMPORARY VIEW temp_view AS
SELECT * FROM dbname.basic_table LIMIT 100;

-- 7. 创建JDBC连接表（连接外部数据库）
CREATE TABLE dbname.jdbc_table (
                                   id INTEGER,
                                   name VARCHAR,
                                   created_date DATE
)
    WITH (
        connector = 'jdbc',
        connection_url = 'jdbc:postgresql://postgres-host:5432/mydb',
        connection_user = 'user',
        connection_password = 'password',
        table_name = 'source_table'
        );

-- 8. 创建Kafka表（需要Raptor插件）
-- CREATE TABLE dbname.kafka_table (
--     id BIGINT,
--     message VARCHAR,
--     timestamp TIMESTAMP
-- )
-- WITH (
--     connector = 'kafka',
--     kafka_topic = 'my-topic',
--     kafka_nodes = 'kafka-broker:9092',
--     kafka_group_id = 'presto-group',
--     format = 'json'
-- );

-- 9. 创建Redis表（需要Redis插件）
-- CREATE TABLE dbname.redis_table (
--     key VARCHAR,
--     value VARCHAR
-- )
-- WITH (
--     connector = 'redis',
--     redis_hosts = 'redis-host:6379',
--     redis_key_prefix = 'presto:'
-- );

-- 10. 创建分区表（Hive风格）
CREATE TABLE dbname.partitioned_table (
                                          id BIGINT,
                                          name VARCHAR,
                                          value DOUBLE,
                                          category VARCHAR
)
    WITH (
        format = 'ORC',
        partitioned_by = ARRAY['category'],
        external_location = 's3://my-bucket/dbname/partitioned_table/'
        );

-- 11. 创建分桶表（Hive风格）
CREATE TABLE dbname.bucketed_table (
                                       user_id BIGINT,
                                       event_name VARCHAR,
                                       event_time TIMESTAMP,
                                       event_value DOUBLE
)
    WITH (
        format = 'ORC',
        partitioned_by = ARRAY['dt'],
        bucketed_by = ARRAY['user_id'],
        bucket_count = 10,
        external_location = 's3://my-bucket/dbname/bucketed_table/'
        );

-- 12. 创建Iceberg表（需要Iceberg连接器）
-- CREATE TABLE iceberg.dbname.iceberg_table (
--     id BIGINT,
--     data VARCHAR,
--     event_time TIMESTAMP
-- )
-- WITH (
--     format = 'PARQUET',
--     partitioning = ARRAY['year(event_time)'],
--     location = 's3://my-bucket/dbname/iceberg_table/'
-- );

-- 13. 创建Delta Lake表（需要Delta Lake连接器）
-- CREATE TABLE delta.dbname.delta_table (
--     id BIGINT,
--     name VARCHAR,
--     value DOUBLE
-- )
-- WITH (
--     location = 's3://my-bucket/dbname/delta_table/'
-- );

-- 14. 创建Hudi表（需要Hudi连接器）
-- CREATE TABLE hudi.dbname.hudi_table (
--     id BIGINT,
--     name VARCHAR,
--     value DOUBLE,
--     ts TIMESTAMP
-- )
-- WITH (
--     primary_key = 'id',
--     type = 'COPY_ON_WRITE',
--     location = 's3://my-bucket/dbname/hudi_table/'
-- );

-- 15. 创建临时函数
CREATE TEMPORARY FUNCTION dbname.temp_add AS 'com.example.udf.AddFunction';

-- 16. 创建标量函数
CREATE FUNCTION dbname.my_upper(x VARCHAR)
    RETURNS VARCHAR
    LANGUAGE SQL
    AS 'SELECT upper(x)';

-- 17. 创建聚合函数
CREATE AGGREGATE FUNCTION dbname.my_avg(x DOUBLE)
RETURNS DOUBLE
LANGUAGE SQL
AS 'SELECT avg(x)';

-- 插入数据示例（Presto通常不直接支持INSERT INTO，需要通过Hive或其他方式）
-- 对于内存表可以这样插入：
INSERT INTO dbname.memory_table VALUES (4, 'Item D', 321.54);

-- 对于Hive表，通常使用Hive或写入文件后加载
-- 示例：从其他表插入数据
INSERT INTO dbname.partitioned_table
SELECT
    id,
    name,
    value,
    category
FROM dbname.ctas_table
WHERE category = 'high';

-- 从文件加载数据（通过Hive）
-- CALL hive.system.create_empty_table(
--     schema_name => 'dbname',
--     table_name => 'new_table',
--     column_types => ARRAY['integer', 'varchar', 'double'],
--     file_format => 'ORC',
--     location => 's3://my-bucket/dbname/new_table/'
-- );

-- 修改表结构（Presto支持有限，通常通过Hive）
-- ALTER TABLE dbname.basic_table ADD COLUMN new_column VARCHAR;

-- 重命名表
ALTER TABLE dbname.memory_table RENAME TO dbname.old_memory_table;

-- 删除表
DROP TABLE IF EXISTS dbname.old_memory_table;

-- 删除视图
DROP VIEW IF EXISTS dbname.example_view;

-- 删除函数
DROP FUNCTION IF EXISTS dbname.my_upper;

-- 删除Schema
DROP SCHEMA IF EXISTS hive.dbname;