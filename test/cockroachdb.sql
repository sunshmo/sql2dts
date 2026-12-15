-- 创建数据库
CREATE DATABASE dbname;

-- 设置数据库
SET DATABASE = dbname;

-- 1. 基本表创建方式（包含所有CockroachDB数据类型）
CREATE TABLE dbname.basic_table (
    -- 数值类型
                                    id INT8 PRIMARY KEY,                             -- 64位整数(同BIGINT)
                                    int_col INT4,                                    -- 32位整数(同INTEGER)
                                    smallint_col INT2,                               -- 16位整数(同SMALLINT)
                                    bigint_col INT8,                                 -- 64位整数
                                    decimal_col DECIMAL(10,2),                       -- 精确小数(10,2)
                                    numeric_col NUMERIC(15,5),                       -- 精确小数(15,5)
                                    real_col FLOAT4,                                 -- 32位浮点数(同REAL)
                                    double_col FLOAT8,                               -- 64位浮点数(同DOUBLE)

    -- 字符串类型
                                    varchar_col VARCHAR(255),                        -- 变长字符串
                                    char_col CHAR(10),                               -- 定长字符串
                                    text_col TEXT,                                   -- 不限长度文本
                                    bytes_col BYTES,                                 -- 二进制数据

    -- 布尔类型
                                    bool_col BOOL,                                   -- TRUE/FALSE

    -- 日期时间类型
                                    date_col DATE,                                   -- 日期
                                    time_col TIME,                                   -- 时间
                                    timestamp_col TIMESTAMP,                         -- 时间戳(不带时区)
                                    timestamptz_col TIMESTAMPTZ,                    -- 带时区时间戳
                                    interval_col INTERVAL,                           -- 时间间隔

    -- 网络地址类型
                                    inet_col INET,                                   -- IPv4或IPv6地址
                                    uuid_col UUID,                                   -- UUID

    -- JSON类型
                                    json_col JSONB,                                  -- JSON数据(二进制格式)

    -- 数组类型
                                    int_array_col INT4[],                            -- 整数数组
                                    text_array_col TEXT[],                           -- 文本数组
                                    bool_array_col BOOL[],                           -- 布尔数组

    -- 计算列
                                    computed_col STRING AS (varchar_col || '_computed') STORED,

    -- 默认值
                                    created_at TIMESTAMPTZ DEFAULT now(),
                                    updated_at TIMESTAMPTZ DEFAULT now(),

    -- 约束
                                    CONSTRAINT check_positive CHECK (int_col > 0),
                                    CONSTRAINT unique_varchar UNIQUE (varchar_col)
);

-- 2. 创建分区表
CREATE TABLE dbname.partitioned_table (
                                          id INT8,
                                          region STRING,
                                          event_time TIMESTAMPTZ,
                                          data JSONB,
                                          PRIMARY KEY (region, id)
) PARTITION BY LIST (region) (
    PARTITION us_west VALUES IN ('us-west-1', 'us-west-2'),
    PARTITION us_east VALUES IN ('us-east-1', 'us-east-2'),
    PARTITION europe VALUES IN ('eu-west-1', 'eu-central-1'),
    PARTITION asia VALUES IN ('ap-southeast-1', 'ap-northeast-1'),
    PARTITION other VALUES IN (DEFAULT)
);

-- 3. 创建临时表
CREATE TEMP TABLE temp_table (
    session_id UUID,
    user_data JSONB,
    expires_at TIMESTAMPTZ
);

-- 4. 创建CTAS (CREATE TABLE AS SELECT) 表
CREATE TABLE dbname.ctas_table AS
SELECT
    id,
    varchar_col,
    date_col,
    json_col->>'name' AS name,
    now() AS load_time
    FROM dbname.basic_table
    WHERE bool_col = TRUE;

-- 5. 创建LIKE方式表（复制表结构）
CREATE TABLE dbname.like_table (LIKE dbname.basic_table INCLUDING ALL);

-- 6. 创建带有GEOGRAPHY类型的表（需要启用Spatial特性）
CREATE TABLE dbname.spatial_table (
                                      id INT8 PRIMARY KEY,
                                      name STRING,
                                      location GEOGRAPHY(POINT, 4326),
                                      area GEOGRAPHY(POLYGON, 4326)
);

-- 7. 创建带有全文搜索的表
CREATE TABLE dbname.search_table (
                                     id INT8 PRIMARY KEY,
                                     title STRING,
                                     content TEXT,
                                     search_index TSVECTOR GENERATED ALWAYS AS (to_tsvector('english', title || ' ' || content)) STORED
);

-- 创建全文搜索索引
CREATE INVERTED INDEX idx_search_content ON dbname.search_table (search_index);

-- 8. 创建带有外键的表
CREATE TABLE dbname.related_table (
                                      related_id INT8 PRIMARY KEY,
                                      basic_id INT8 REFERENCES dbname.basic_table (id) ON DELETE CASCADE,
                                      description TEXT,
                                      created_at TIMESTAMPTZ DEFAULT now()
);

-- 9. 创建序列
CREATE SEQUENCE dbname.my_sequence START 1 INCREMENT 1;

-- 10. 创建物化视图
CREATE MATERIALIZED VIEW dbname.materialized_view AS
SELECT
    date_trunc('day', created_at) AS day,
    COUNT(*) AS row_count,
    AVG(int_col) AS avg_value
FROM dbname.basic_table
GROUP BY 1
WITH DATA;

-- 11. 创建视图
CREATE VIEW dbname.example_view AS
SELECT
    id,
    varchar_col,
    EXTRACT(YEAR FROM date_col) AS year,
    json_col->>'name' AS name
FROM dbname.basic_table
WHERE bool_col = TRUE;

-- 12. 创建临时视图
CREATE TEMP VIEW temp_view AS
SELECT * FROM dbname.basic_table LIMIT 100;

-- 13. 创建带有TTL的表（行级过期）
CREATE TABLE dbname.ttl_table (
                                  id INT8 PRIMARY KEY,
                                  data JSONB,
                                  expires_at TIMESTAMPTZ DEFAULT now() + INTERVAL '30 days',
                                  INDEX (expires_at)
) WITH (ttl_expire_after = '30 days');

-- 14. 创建多区域表（企业版功能）
-- CREATE TABLE dbname.multi_region_table (
--     id INT8 PRIMARY KEY,
--     region STRING,
--     data JSONB
-- ) LOCALITY REGIONAL BY ROW;

-- 15. 创建带有GIN索引的表（JSONB高效查询）
CREATE TABLE dbname.jsonb_table (
                                    id INT8 PRIMARY KEY,
                                    metadata JSONB,
                                    INDEX idx_gin_metadata (metadata) USING GIN
);

-- 16. 创建带有部分索引的表
CREATE TABLE dbname.partial_index_table (
                                            id INT8 PRIMARY KEY,
                                            status STRING,
                                            data TEXT,
                                            INDEX idx_active_data (data) WHERE status = 'active'
);

-- 17. 创建带有覆盖索引的表
CREATE TABLE dbname.covering_index_table (
                                             id INT8 PRIMARY KEY,
                                             category STRING,
                                             value FLOAT8,
                                             INDEX idx_category_value (category) INCLUDE (value)
);

-- 18. 创建带有哈希分片索引的表
CREATE TABLE dbname.hash_sharded_table (
                                           id INT8 PRIMARY KEY USING HASH WITH BUCKET_COUNT = 8,
                                           data TEXT
);

-- 19. 创建变更数据捕获（CDC）表
CREATE TABLE dbname.cdc_table (
                                  id INT8 PRIMARY KEY,
                                  name STRING,
                                  value FLOAT8,
                                  updated_at TIMESTAMPTZ DEFAULT now()
) WITH (sql_updates = true, changefeed = 'enabled');

-- 20. 创建外部表（连接外部数据源）
-- CREATE EXTERNAL TABLE dbname.external_csv_table (
--     id INT8,
--     name STRING,
--     value FLOAT8
-- ) LOCAL DATA 's3://bucket/path/to/file.csv' WITH (format = 'csv');

-- 插入数据示例
INSERT INTO dbname.basic_table (
    id, int_col, smallint_col, bigint_col, decimal_col, numeric_col,
    real_col, double_col, varchar_col, char_col, text_col, bytes_col,
    bool_col, date_col, time_col, timestamp_col, timestamptz_col,
    interval_col, inet_col, uuid_col, json_col, int_array_col,
    text_array_col, bool_array_col
) VALUES (
             1, 123456, 12345, 9223372036854775807, 1234.56, 123456789.12345,
             3.4028235e38, 1.7976931348623157e308, '变长字符串', '定长', '长文本数据',
             b'\xDEADBEEF', TRUE, '2023-01-01', '12:34:56', '2023-01-01 12:34:56',
             '2023-01-01 12:34:56+00:00', '1 day 2 hours', '192.168.1.1',
             'a0eebc99-9c0b-4ef8-bb6d-6bb9bd380a11',
             '{"name": "John", "age": 30, "active": true}',
             ARRAY[1,2,3,4,5], ARRAY['a','b','c'], ARRAY[TRUE,FALSE,TRUE]
         );

-- 批量插入数据
INSERT INTO dbname.basic_table (
    id, int_col, varchar_col, date_col, bool_col
)
SELECT
    i,
    random() * 1000,
    'Item ' || i,
    '2023-01-01'::DATE + (i || ' days')::INTERVAL,
        i % 2 = 0
FROM generate_series(1, 1000) AS i;

-- 更新数据
UPDATE dbname.basic_table
SET varchar_col = '更新后的字符串',
    updated_at = now()
WHERE id = 1;

-- 删除数据
DELETE FROM dbname.basic_table WHERE id = 100;

-- 修改表结构（添加列）
ALTER TABLE dbname.basic_table ADD COLUMN new_column STRING;

-- 修改表结构（修改列）
ALTER TABLE dbname.basic_table ALTER COLUMN new_column SET DATA TYPE STRING(100);

-- 修改表结构（删除列）
ALTER TABLE dbname.basic_table DROP COLUMN new_column;

-- 创建索引（已有表）
CREATE INDEX idx_basic_table_date ON dbname.basic_table (date_col);

-- 创建唯一索引
CREATE UNIQUE INDEX idx_basic_table_varchar ON dbname.basic_table (varchar_col);

-- 删除索引
DROP INDEX dbname.idx_basic_table_date;

-- 刷新物化视图
REFRESH MATERIALIZED VIEW dbname.materialized_view;

-- 删除表
DROP TABLE dbname.related_table;

-- 删除视图
DROP VIEW dbname.example_view;

-- 删除序列
DROP SEQUENCE dbname.my_sequence;

-- 删除数据库
DROP DATABASE dbname CASCADE;