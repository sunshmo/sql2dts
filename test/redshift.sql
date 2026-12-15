-- 创建包含所有基本数据类型的表
CREATE TABLE dbname.basic_data_types (
                                         id BIGINT IDENTITY(1,1) PRIMARY KEY,
                                         smallint_col SMALLINT,          -- 2字节有符号整数，范围-32768到32767
                                         integer_col INTEGER,            -- 4字节有符号整数，范围-2147483648到2147483647
                                         bigint_col BIGINT,              -- 8字节有符号整数，范围-9223372036854775808到9223372036854775807
                                         decimal_col DECIMAL(10,2),      -- 精确数值，10位总精度，2位小数
                                         numeric_col NUMERIC(8,4),       -- 同DECIMAL
                                         real_col REAL,                  -- 4字节单精度浮点数
                                         double_col DOUBLE PRECISION,    -- 8字节双精度浮点数
                                         boolean_col BOOLEAN,            -- TRUE或FALSE
                                         char_col CHAR(10),              -- 固定长度字符串，最多4096字节
                                         varchar_col VARCHAR(255),       -- 可变长度字符串，最多65535字节
                                         date_col DATE,                  -- 日期，从4713 BC到294276 AD
                                         timestamp_col TIMESTAMP,        -- 日期和时间（无时区）
                                         timestamptz_col TIMESTAMPTZ,   -- 带时区的时间戳
                                         time_col TIME,                  -- 时间（无日期）
                                         timetz_col TIMETZ               -- 带时区的时间
);

-- 创建包含高级数据类型的表
CREATE TABLE dbname.advanced_data_types (
                                            id BIGINT IDENTITY(1,1) PRIMARY KEY,
                                            geometry_col GEOMETRY,          -- 几何数据类型（点、线、多边形等）
                                            hllsketch_col HLLSKETCH,        -- HyperLogLog sketch
                                            super_col SUPER,                -- 半结构化数据（类似JSON）
                                            varbyte_col VARBYTE(100)        -- 二进制数据
);

-- 创建包含时间序列和排序键的表（优化查询性能）
CREATE TABLE dbname.time_series_data (
                                         event_id BIGINT IDENTITY(1,1),
                                         event_time TIMESTAMP NOT NULL,
                                         user_id BIGINT,
                                         event_name VARCHAR(100),
                                         metric_value DOUBLE PRECISION,
                                         PRIMARY KEY (event_id, event_time)
                                             SORTKEY (event_time);

-- 创建包含分布键的表（优化数据分布）
CREATE TABLE dbname.distributed_data (
                                         customer_id BIGINT NOT NULL,
                                         order_id BIGINT NOT NULL,
                                         order_date DATE NOT NULL,
                                         product_id BIGINT,
                                         quantity INTEGER,
                                         amount DECIMAL(10,2),
                                         PRIMARY KEY (customer_id, order_id))
    DISTKEY (customer_id)
SORTKEY (order_date);

-- 创建包含外部表的定义（引用S3数据）
CREATE EXTERNAL TABLE dbname.external_s3_data (
    id INTEGER,
    name VARCHAR(100),
    value DECIMAL(10,2))
ROW FORMAT DELIMITED
FIELDS TERMINATED BY ','
STORED AS TEXTFILE
LOCATION 's3://your-bucket/path/to/data/';

-- 创建包含压缩编码的表（优化存储）
CREATE TABLE dbname.compressed_data (
                                        id BIGINT ENCODE DELTA,
                                        description VARCHAR(255) ENCODE ZSTD,
                                        category VARCHAR(50) ENCODE BYTEDICT,
                                        price DECIMAL(10,2) ENCODE DELTA32K,
                                        quantity INTEGER ENCODE RUNLENGTH,
                                        is_active BOOLEAN ENCODE RAW,
                                        created_at TIMESTAMP ENCODE DELTA
);

-- 创建包含临时表的表
CREATE TEMPORARY TABLE dbname.temp_session_data (
    session_id VARCHAR(100),
    user_data SUPER,
    expires_at TIMESTAMP
);

-- 创建包含分区表的表（Redshift自动管理分区）
CREATE TABLE dbname.partitioned_data (
                                         id BIGINT,
                                         region VARCHAR(20),
                                         metric_date DATE,
                                         value DOUBLE PRECISION
)
    PARTITION BY RANGE(metric_date) (
    START (DATE '2023-01-01') END (DATE '2023-12-31') EVERY (INTERVAL '1 month')
);

-- 创建包含物化视图的表（预计算查询结果）
CREATE MATERIALIZED VIEW dbname.monthly_sales_mv
AUTO REFRESH YES
AS
SELECT
    DATE_TRUNC('month', order_date) AS month,
    region,
    SUM(amount) AS total_sales,
    COUNT(*) AS order_count
FROM dbname.distributed_data
GROUP BY 1, 2;

-- 创建包含JSON数据的表（使用SUPER类型）
CREATE TABLE dbname.json_data (
                                  id BIGINT IDENTITY(1,1) PRIMARY KEY,
                                  doc_id VARCHAR(100),
                                  json_data SUPER,
                                  created_at TIMESTAMP DEFAULT GETDATE()
);

-- 创建包含数组的表（使用SUPER类型）
CREATE TABLE dbname.array_data (
                                   id BIGINT IDENTITY(1,1) PRIMARY KEY,
                                   tags SUPER,                    -- 字符串数组
                                   values SUPER,                  -- 数值数组
                                   dimensions SUPER               -- 多维数组
);

-- 插入测试数据
INSERT INTO dbname.basic_data_types (
    smallint_col, integer_col, bigint_col, decimal_col, numeric_col,
    real_col, double_col, boolean_col, char_col, varchar_col,
    date_col, timestamp_col, timestamptz_col, time_col, timetz_col
) VALUES (
             32767, 2147483647, 9223372036854775807, 1234567.89, 1234.5678,
             3.40282E38, 1.7976931348623157E308, TRUE, 'fixed', 'variable length',
             '2023-01-01', '2023-01-01 12:34:56', '2023-01-01 12:34:56+00', '12:34:56', '12:34:56+00'
         );

-- 插入SUPER类型数据
INSERT INTO dbname.json_data (doc_id, json_data)
VALUES (
           'doc123',
           JSON_PARSE('{
        "name": "John Doe",
        "age": 35,
        "address": {
            "street": "123 Main St",
            "city": "Anytown"
        },
        "interests": ["reading", "hiking", "coding"]
    }')
       );

-- 创建视图
CREATE VIEW dbname.data_summary AS
SELECT
    b.id,
    b.varchar_col AS description,
    d.amount,
    j.json_data.name::VARCHAR AS customer_name
FROM dbname.basic_data_types b
         JOIN dbname.distributed_data d ON b.id = d.customer_id
         JOIN dbname.json_data j ON b.id = j.id::BIGINT;

-- 创建存储过程
CREATE OR REPLACE PROCEDURE dbname.update_metrics()
AS $$
BEGIN
    -- 更新月度销售数据
    REFRESH MATERIALIZED VIEW dbname.monthly_sales_mv;

    -- 记录操作日志
INSERT INTO dbname.json_data (doc_id, json_data)
VALUES (
           'log_' || TO_CHAR(GETDATE(), 'YYYYMMDD_HH24MISS'),
           JSON_PARSE('{"action": "metrics_update", "timestamp": "' || GETDATE() || '"}')
       );
END;
$$ LANGUAGE plpgsql;