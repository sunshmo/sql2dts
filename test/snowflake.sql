-- 创建数据库
CREATE DATABASE IF NOT EXISTS dbname
COMMENT = '包含所有Snowflake数据类型的示例数据库';

USE DATABASE dbname;

-- 1. 基本表创建方式（包含所有Snowflake数据类型）
CREATE OR REPLACE TABLE dbname.basic_table (
    -- 数值类型
    number_int INTEGER COMMENT '整数类型(同INT, INT4, BIGINT, INT8)',
    number_float FLOAT COMMENT '浮点数类型(同FLOAT4, FLOAT8, DOUBLE, REAL)',
    number_decimal DECIMAL(10,2) COMMENT '精确小数(10,2)',
    number_numeric NUMERIC(15,5) COMMENT '数值类型(同DECIMAL)',

    -- 字符串类型
    string_varchar VARCHAR(255) COMMENT '变长字符串(1-16,777,216字节)',
    string_char CHAR(10) COMMENT '定长字符串(1-16,777,216字节)',
    string_text TEXT COMMENT '文本类型(同VARCHAR)',
    string_binary BINARY COMMENT '二进制数据(最大8MB)',
    string_varbinary VARBINARY COMMENT '变长二进制数据(最大8MB)',

    -- 布尔类型
    boolean_col BOOLEAN COMMENT '布尔值(TRUE/FALSE)',

    -- 日期时间类型
    date_col DATE COMMENT '日期(0001-01-01到9999-12-31)',
    time_col TIME COMMENT '时间(00:00:00到23:59:59.999999999)',
    datetime_col DATETIME COMMENT '日期时间(同TIMESTAMP_NTZ)',
    timestamp_ntz TIMESTAMP_NTZ COMMENT '不带时区的时间戳',
    timestamp_ltz TIMESTAMP_LTZ COMMENT '本地时区的时间戳',
    timestamp_tz TIMESTAMP_TZ COMMENT '带时区的时间戳',

    -- 半结构化类型
    variant_col VARIANT COMMENT '半结构化数据(JSON, XML等)',
    object_col OBJECT COMMENT '键值对对象',
    array_col ARRAY COMMENT '数组类型',

    -- 地理空间类型
    geography_col GEOGRAPHY COMMENT '地理空间数据(WGS84)',

    -- 高级类型
    uuid_col UUID COMMENT 'UUID类型',

    -- 列约束
    id INTEGER PRIMARY KEY COMMENT '主键约束',
    unique_col VARCHAR(100) UNIQUE COMMENT '唯一约束',
    not_null_col STRING NOT NULL COMMENT '非空约束',
    default_col TIMESTAMP_LTZ DEFAULT CURRENT_TIMESTAMP() COMMENT '默认值',

    -- 动态表函数列
    generated_col STRING AS (CONCAT(string_varchar, '_generated')) COMMENT '生成列',

    -- 标签和注释
    tagged_col STRING TAG ('department' = 'finance', 'sensitivity' = 'high') COMMENT '带标签的列'
)
COMMENT = '包含所有Snowflake数据类型的表'
CLUSTER BY (date_col, id)
DATA_RETENTION_TIME_IN_DAYS = 90
CHANGE_TRACKING = TRUE
TAG ('department' = 'analytics', 'owner' = 'data_team');

-- 2. 创建临时表
CREATE OR REPLACE TEMPORARY TABLE dbname.temp_table (
    session_id STRING,
    user_data VARIANT,
    expires_at TIMESTAMP_LTZ
)
COMMENT = '临时表(会话结束时自动删除)';

-- 3. 创建瞬态表（不保留历史）
CREATE OR REPLACE TRANSIENT TABLE dbname.transient_table (
    id INTEGER,
    name STRING,
    value FLOAT
)
COMMENT = '瞬态表(不保留Time Travel数据)';

-- 4. 创建外部表（指向S3）
CREATE OR REPLACE EXTERNAL TABLE dbname.external_s3_table (
    id INTEGER AS (value:c1::INTEGER),
    name STRING AS (value:c2::STRING),
    date DATE AS (value:c3::DATE)
)
LOCATION = @s3_stage/data/files/
FILE_FORMAT = (TYPE = CSV FIELD_OPTIONALLY_ENCLOSED_BY = '"')
PATTERN = '.*[.]csv'
COMMENT = '指向S3的外部表';

-- 5. 创建克隆表
CREATE OR REPLACE TABLE dbname.cloned_table CLONE dbname.basic_table
COMMENT = '克隆表(源表数据的快照)';

-- 6. 创建CTAS (CREATE TABLE AS SELECT) 表
CREATE OR REPLACE TABLE dbname.ctas_table AS
SELECT
    id,
    string_varchar,
    date_col,
    variant_col:customer_id::STRING AS customer_id,
        CURRENT_TIMESTAMP() AS load_time
FROM dbname.basic_table
WHERE date_col >= DATEADD(month, -1, CURRENT_DATE());

-- 7. 创建LIKE方式表（复制表结构）
CREATE OR REPLACE TABLE dbname.like_table LIKE dbname.basic_table
COMMENT = '复制表结构(不包含数据)';

-- 8. 创建动态表（使用外部函数）
CREATE OR REPLACE DYNAMIC TABLE dbname.dynamic_table
TARGET_LAG = '5 minutes'
WAREHOUSE = COMPUTE_WH
AS
SELECT
    user_id,
    COUNT(*) AS event_count,
    SUM(amount) AS total_amount
FROM source_event_table
GROUP BY user_id;

-- 9. 创建分区表（自动分区）
CREATE OR REPLACE TABLE dbname.partitioned_table (
    id INTEGER,
    event_name STRING,
    event_time TIMESTAMP_NTZ,
    event_value FLOAT,
    country_code STRING
)
CLUSTER BY (DATE_TRUNC('month', event_time), country_code)
COMMENT = '按月和国家的自动分区表';

-- 10. 创建物化视图
CREATE OR REPLACE MATERIALIZED VIEW dbname.materialized_view
COMMENT = '物化视图(预计算查询结果)'
AS
SELECT
    DATE_TRUNC('day', event_time) AS day,
    event_name,
    COUNT(*) AS event_count,
    AVG(event_value) AS avg_value
FROM dbname.partitioned_table
GROUP BY 1, 2;

-- 11. 创建安全视图
CREATE OR REPLACE SECURE VIEW dbname.secure_view
COMMENT = '安全视图(保护底层数据)'
AS
SELECT
    id,
    name,
    value
FROM sensitive_table
WHERE department = CURRENT_ROLE();

-- 12. 创建递归视图
CREATE OR REPLACE RECURSIVE VIEW dbname.recursive_view (id, name, path, level) AS
WITH RECURSIVE org_hierarchy AS (
    SELECT id, name, name AS path, 1 AS level
    FROM org_structure
    WHERE manager_id IS NULL

    UNION ALL

    SELECT o.id, o.name,
           h.path || ' > ' || o.name,
           h.level + 1
    FROM org_structure o
    JOIN org_hierarchy h ON o.manager_id = h.id
)
SELECT * FROM org_hierarchy;

-- 13. 创建临时视图
CREATE OR REPLACE TEMPORARY VIEW dbname.temp_view AS
SELECT * FROM dbname.basic_table WHERE date_col = CURRENT_DATE();

-- 14. 创建文件格式
CREATE OR REPLACE FILE FORMAT dbname.csv_format
TYPE = CSV
COMPRESSION = AUTO
FIELD_DELIMITER = ','
RECORD_DELIMITER = '\n'
SKIP_HEADER = 1
NULL_IF = ('NULL', 'null')
COMMENT = 'CSV文件格式定义';

-- 15. 创建阶段
CREATE OR REPLACE STAGE dbname.s3_stage
URL = 's3://bucket/path/'
CREDENTIALS = (AWS_KEY_ID = '...' AWS_SECRET_KEY = '...')
FILE_FORMAT = dbname.csv_format
COMMENT = 'S3外部阶段';

-- 16. 创建序列
CREATE OR REPLACE SEQUENCE dbname.id_sequence
START = 1
INCREMENT = 1
COMMENT = 'ID生成序列';

-- 17. 创建函数
CREATE OR REPLACE FUNCTION dbname.calculate_discount(price FLOAT, rate FLOAT)
RETURNS FLOAT
AS 'price * (1 - rate)'
COMMENT = '计算折扣价格';

-- 18. 创建存储过程
CREATE OR REPLACE PROCEDURE dbname.load_daily_data()
RETURNS STRING
LANGUAGE JAVASCRIPT
AS
$$
    // JavaScript代码
    var stmt = snowflake.createStatement({
        sqlText: `COPY INTO dbname.partitioned_table
                 FROM @dbname.s3_stage/daily/
                 FILE_FORMAT = (FORMAT_NAME = dbname.csv_format)`
    });
    stmt.execute();
return "Daily data loaded successfully";
$$
COMMENT = '加载每日数据的存储过程';

-- 19. 创建任务
CREATE OR REPLACE TASK dbname.daily_load_task
WAREHOUSE = COMPUTE_WH
SCHEDULE = 'USING CRON 0 2 * * * UTC'
AS
CALL dbname.load_daily_data();

-- 20. 创建流
CREATE OR REPLACE STREAM dbname.change_stream
ON TABLE dbname.basic_table
COMMENT = '表变更数据流';

-- 插入数据示例
INSERT INTO dbname.basic_table (
    number_int, number_float, number_decimal, number_numeric,
    string_varchar, string_char, string_text, string_binary, string_varbinary,
    boolean_col, date_col, time_col, datetime_col,
    timestamp_ntz, timestamp_ltz, timestamp_tz,
    variant_col, object_col, array_col, geography_col, uuid_col,
    id, unique_col, not_null_col
) VALUES (
             123456, 123.456, 1234.56, 12345.67890,
             '示例字符串', 'fixed', '长文本数据',
             TO_BINARY(HEX_ENCODE('binary data')), TO_BINARY(HEX_ENCODE('varbinary data')),
             TRUE, CURRENT_DATE(), CURRENT_TIME(), CURRENT_TIMESTAMP(),
             CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP(), CURRENT_TIMESTAMP(),
             PARSE_JSON('{"key": "value", "nested": {"id": 1}}'),
             OBJECT_CONSTRUCT('key', 'value', 'num', 123),
             ARRAY_CONSTRUCT(1, 2, 3, 4, 5),
             ST_GEOGRAPHYFROMWKT('POINT(-122.335167 47.608013)'),
             UUID_STRING(),
             1, 'unique_value_1', '非空值'
         );

-- 批量插入数据
INSERT INTO dbname.basic_table
SELECT
    SEQ8() AS id,
    RANDOM() * 1000 AS number_float,
    'Item ' || SEQ8() AS string_varchar,
    CURRENT_DATE() - UNIFORM(1, 365, RANDOM())::INT AS date_col,
        CURRENT_TIMESTAMP() AS timestamp_ltz,
    PARSE_JSON(OBJECT_CONSTRUCT('id', SEQ8(), 'value', RANDOM())) AS variant_col
FROM TABLE(GENERATOR(ROWCOUNT => 1000));

-- 从阶段加载数据
COPY INTO dbname.partitioned_table
    FROM @dbname.s3_stage/events/
    FILE_FORMAT = (FORMAT_NAME = dbname.csv_format)
    PATTERN = '.*events.*[.]csv';

-- 修改表结构
ALTER TABLE dbname.basic_table
    ADD COLUMN new_column STRING DEFAULT 'default_value' COMMENT '新增列',
MODIFY COLUMN string_varchar SET TAG ('department' = 'marketing'),
DROP COLUMN deprecated_column;

-- 设置表属性
ALTER TABLE dbname.basic_table SET
    DATA_RETENTION_TIME_IN_DAYS = 30,
    CHANGE_TRACKING = FALSE,
    COMMENT = '更新后的表注释';

-- 添加标签
ALTER TABLE dbname.basic_table SET TAG (
    'data_owner' = 'analytics_team',
    'data_classification' = 'confidential'
    );

-- 删除表
DROP TABLE IF EXISTS dbname.temp_table;
DROP TABLE IF EXISTS dbname.transient_table;

-- 删除视图
DROP VIEW IF EXISTS dbname.temp_view;
DROP VIEW IF EXISTS dbname.secure_view;

-- 删除数据库
DROP DATABASE IF EXISTS dbname;