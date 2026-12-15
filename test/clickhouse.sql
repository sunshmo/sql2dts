-- 创建数据库
CREATE DATABASE IF NOT EXISTS dbname
ENGINE = Atomic
COMMENT '包含所有ClickHouse数据类型的示例数据库';

USE dbname;

-- 1. 基本表创建方式（包含所有ClickHouse数据类型）
CREATE TABLE dbname.basic_table
(
    -- 整数类型
    `int8_col` Int8 COMMENT '8位有符号整数(-128~127)',
    `int16_col` Int16 COMMENT '16位有符号整数(-32768~32767)',
    `int32_col` Int32 COMMENT '32位有符号整数(-2147483648~2147483647)',
    `int64_col` Int64 COMMENT '64位有符号整数(-9223372036854775808~9223372036854775807)',
    `int128_col` Int128 COMMENT '128位有符号整数',
    `int256_col` Int256 COMMENT '256位有符号整数',
    `uint8_col` UInt8 COMMENT '8位无符号整数(0~255)',
    `uint16_col` UInt16 COMMENT '16位无符号整数(0~65535)',
    `uint32_col` UInt32 COMMENT '32位无符号整数(0~4294967295)',
    `uint64_col` UInt64 COMMENT '64位无符号整数(0~18446744073709551615)',
    `uint128_col` UInt128 COMMENT '128位无符号整数',
    `uint256_col` UInt256 COMMENT '256位无符号整数',

    -- 浮点类型
    `float32_col` Float32 COMMENT '32位浮点数(单精度)',
    `float64_col` Float64 COMMENT '64位浮点数(双精度)',
    `decimal32_col` Decimal32(4) COMMENT '32位十进制数(精度4)',
    `decimal64_col` Decimal64(8) COMMENT '64位十进制数(精度8)',
    `decimal128_col` Decimal128(18) COMMENT '128位十进制数(精度18)',
    `decimal256_col` Decimal256(38) COMMENT '256位十进制数(精度38)',

    -- 布尔类型
    `bool_col` Bool COMMENT '布尔值(true/false)',

    -- 字符串类型
    `string_col` String COMMENT '不限长度字符串',
    `fixedstring_col` FixedString(10) COMMENT '固定长度字符串(10字节)',
    `uuid_col` UUID COMMENT 'UUID类型',

    -- 日期时间类型
    `date_col` Date COMMENT '日期(1970-01-01~2106-02-07)',
    `date32_col` Date32 COMMENT '扩展日期(1900-01-01~2299-12-31)',
    `datetime_col` DateTime COMMENT '时间戳(精度秒)',
    `datetime64_col` DateTime64(3, 'UTC') COMMENT '高精度时间戳(毫秒)',

    -- 枚举类型
    `enum8_col` Enum8('a' = 1, 'b' = 2, 'c' = 3) COMMENT '8位枚举',
    `enum16_col` Enum16('low' = 10, 'medium' = 20, 'high' = 30) COMMENT '16位枚举',

    -- 数组类型
    `int_array_col` Array(Int32) COMMENT '整数数组',
    `string_array_col` Array(String) COMMENT '字符串数组',
    `nested_array_col` Array(Array(Int32)) COMMENT '嵌套数组',

    -- 元组类型
    `tuple_col` Tuple(Int32, String, Float64) COMMENT '元组类型',

    -- 嵌套类型
    `nested_col` Nested(
        id Int32,
        name String,
        value Float64
    ) COMMENT '嵌套数据结构',

    -- 映射类型
    `map_col` Map(String, Int32) COMMENT '键值对映射',

    -- 特殊类型
    `ipv4_col` IPv4 COMMENT 'IPv4地址',
    `ipv6_col` IPv6 COMMENT 'IPv6地址',
    `geo_point_col` Point COMMENT '地理点坐标',
    `geo_ring_col` Ring COMMENT '地理环',
    `geo_polygon_col` Polygon COMMENT '地理多边形',
    `geo_multi_polygon_col` MultiPolygon COMMENT '地理多多边形',

    -- 低基数类型
    `low_cardinality_col` LowCardinality(String) COMMENT '低基数字符串',

    -- 可空类型
    `nullable_int_col` Nullable(Int32) COMMENT '可空整数',
    `nullable_string_col` Nullable(String) COMMENT '可空字符串',

    -- 聚合函数类型
    `aggregate_function_col` AggregateFunction(uniq, Int32) COMMENT '聚合函数状态',

    -- 物化列
    `materialized_col` Int32 MATERIALIZED int32_col * 2 COMMENT '物化列',

    -- 别名列
    `alias_col` ALIAS int32_col + 10 COMMENT '别名列',

    -- 默认值列
    `default_col` String DEFAULT 'default_value' COMMENT '默认值列',

    -- 表达式默认值列
    `expr_default_col` DateTime DEFAULT now() COMMENT '表达式默认值'
)
    ENGINE = MergeTree()
ORDER BY (int32_col, date_col)
PARTITION BY toYYYYMM(date_col)
TTL date_col + INTERVAL 1 YEAR
SETTINGS index_granularity = 8192
COMMENT '包含所有ClickHouse数据类型的表';

-- 2. 创建复制表（ReplicatedMergeTree）
CREATE TABLE dbname.replicated_table
(
    id Int64,
    event_time DateTime,
    data String
)
    ENGINE = ReplicatedMergeTree('/clickhouse/tables/{shard}/dbname/replicated_table', '{replica}')
ORDER BY (id, event_time)
PARTITION BY toDate(event_time)
SETTINGS index_granularity = 8192;

-- 3. 创建分布式表（Distributed）
CREATE TABLE dbname.distributed_table
(
    id Int64,
    user_id Int32,
    event_date Date,
    value Float64
)
    ENGINE = Distributed('cluster_name', 'dbname', 'local_table', rand());

-- 4. 创建内存表（Memory）
CREATE TABLE dbname.memory_table
(
    id Int32,
    name String,
    value Float64
)
    ENGINE = Memory()
COMMENT '内存表，服务重启后数据丢失';

-- 5. 创建日志引擎表（TinyLog/Log/StripeLog）
CREATE TABLE dbname.tinylog_table
(
    id Int32,
    message String
)
    ENGINE = TinyLog();

CREATE TABLE dbname.log_table
(
    id Int32,
    data String
)
    ENGINE = Log();

CREATE TABLE dbname.stripelog_table
(
    id Int32,
    metrics Nested(
        name String,
        value Float64
    )
)
    ENGINE = StripeLog();

-- 6. 创建集成引擎表（MySQL/PostgreSQL等）
CREATE TABLE dbname.mysql_table
(
    id Int32,
    name String,
    created_at DateTime
)
    ENGINE = MySQL('mysql-host:3306', 'database', 'table', 'user', 'password');

CREATE TABLE dbname.postgresql_table
(
    id Int32,
    data String,
    updated_at DateTime
)
    ENGINE = PostgreSQL('postgres-host:5432', 'database', 'table', 'user', 'password');

-- 7. 创建Kafka引擎表
CREATE TABLE dbname.kafka_table
(
    id Int64,
    message String,
    timestamp DateTime
)
    ENGINE = Kafka()
SETTINGS
    kafka_broker_list = 'kafka-broker:9092',
    kafka_topic_list = 'topic1,topic2',
    kafka_group_name = 'clickhouse_group',
    kafka_format = 'JSONEachRow',
    kafka_num_consumers = 4;

-- 8. 创建物化视图
CREATE MATERIALIZED VIEW dbname.materialized_view
ENGINE = MergeTree()
ORDER BY (toDate(event_time), user_id) AS
SELECT
    user_id,
    event_time,
    count() AS event_count,
    sum(value) AS total_value
FROM dbname.basic_table
GROUP BY
    user_id,
    toDate(event_time);

-- 9. 创建字典
CREATE DICTIONARY dbname.example_dict
(
    id UInt64,
    name String,
    value Float64
)
PRIMARY KEY id
SOURCE(CLICKHOUSE(
    HOST 'localhost' PORT 9000
    USER 'default' PASSWORD ''
    DB 'dbname' TABLE 'basic_table'
    INVALIDATE_QUERY 'SELECT max(updated_at) FROM dbname.basic_table'
))
LIFETIME(MIN 300 MAX 360)
LAYOUT(HASHED())
COMMENT '示例字典';

-- 10. 创建临时表
CREATE TEMPORARY TABLE temp_table
(
    id Int32,
    data String
);

-- 11. 创建视图
CREATE VIEW dbname.example_view AS
SELECT
    user_id,
    toDate(event_time) AS event_date,
    count() AS event_count
FROM dbname.basic_table
GROUP BY
    user_id,
    toDate(event_time);

-- 12. 创建Live视图
CREATE LIVE VIEW dbname.live_view
WITH REFRESH 5 AS
SELECT
    toStartOfMinute(event_time) AS minute,
    count() AS events_per_minute
FROM dbname.basic_table
GROUP BY minute;

-- 13. 创建Window视图
CREATE WINDOW VIEW dbname.window_view
AS
SELECT
    tumbleStart(w_id) AS window_start,
    user_id,
    count() AS event_count
FROM dbname.basic_table
GROUP BY
    tumble(event_time, INTERVAL '1' MINUTE) AS w_id,
    user_id;

-- 14. 创建Null引擎表（用于测试）
CREATE TABLE dbname.null_table
(
    id Int32,
    data String
)
    ENGINE = Null();

-- 15. 创建File引擎表（读写本地文件）
CREATE TABLE dbname.file_table
(
    id Int32,
    name String,
    value Float64
)
    ENGINE = File(CSV)
SETTINGS path = '/path/to/file.csv';

-- 16. 创建URL引擎表（读写远程文件）
CREATE TABLE dbname.url_table
(
    id Int32,
    data String
)
    ENGINE = URL('https://example.com/data.csv', CSV);

-- 17. 创建S3引擎表（读写Amazon S3）
CREATE TABLE dbname.s3_table
(
    id Int32,
    name String,
    value Float64
)
    ENGINE = S3('https://bucket-name.s3.amazonaws.com/path/to/file.parquet',
           'access_key_id', 'secret_access_key', 'Parquet');

-- 18. 创建Merge引擎表（合并多个表）
CREATE TABLE dbname.merge_table
(
    id Int32,
    data String
)
    ENGINE = Merge(dbname, '^basic_table|replicated_table');

-- 19. 创建Buffer引擎表（缓冲表）
CREATE TABLE dbname.buffer_table
(
    id Int32,
    data String,
    timestamp DateTime
)
    ENGINE = Buffer(dbname, 'target_table', 16, 10, 100, 10000, 1000000, 10000000, 100000000);

-- 20. 创建Join引擎表（用于JOIN操作）
CREATE TABLE dbname.join_table
(
    id Int32,
    name String
)
    ENGINE = Join(ANY, LEFT, id);

-- 插入数据示例
INSERT INTO dbname.basic_table (
    int8_col, int16_col, int32_col, int64_col, int128_col, int256_col,
    uint8_col, uint16_col, uint32_col, uint64_col, uint128_col, uint256_col,
    float32_col, float64_col, decimal32_col, decimal64_col, decimal128_col, decimal256_col,
    bool_col, string_col, fixedstring_col, uuid_col,
    date_col, date32_col, datetime_col, datetime64_col,
    enum8_col, enum16_col, int_array_col, string_array_col, nested_array_col,
    tuple_col, map_col, ipv4_col, ipv6_col,
    low_cardinality_col, nullable_int_col, nullable_string_col
) VALUES (
             -128, -32768, -2147483648, -9223372036854775808, -170141183460469231731687303715884105728,
             -57896044618658097711785492504343953926634992332820282019728792003956564819968,
             255, 65535, 4294967295, 18446744073709551615,
             340282366920938463463374607431768211455,
             115792089237316195423570985008687907853269984665640564039457584007913129639935,
             3.4028235e38, 1.7976931348623157e308, 9999.9999, 99999999.99999999,
             999999999999999999.999999999999999999, 99999999999999999999999999999999999999.99999999999999999999,
             true, 'example string', 'fixedstr', generateUUIDv4(),
             '2023-01-01', '2100-01-01', '2023-01-01 12:34:56', '2023-01-01 12:34:56.789',
             'a', 'medium', [1, 2, 3], ['a', 'b', 'c'], [[1, 2], [3, 4]],
             (42, 'tuple value', 3.14), {'key1':1, 'key2':2}, '192.168.0.1', '2001:0db8:85a3:0000:0000:8a2e:0370:7334',
             'low cardinality', NULL, NULL
         );

-- 批量插入数据
INSERT INTO dbname.basic_table
SELECT
    number AS int32_col,
    now() AS datetime_col,
    concat('item_', toString(number)) AS string_col,
    [number, number*2, number*3] AS int_array_col
FROM numbers(10000);

-- 创建表函数
CREATE TABLE FUNCTION dbname.table_function AS (x Int32) ->
SELECT x AS id, concat('value_', toString(x)) AS name;

-- 修改表结构
ALTER TABLE dbname.basic_table
    ADD COLUMN new_col String AFTER string_col,
MODIFY COLUMN int32_col Int64,
COMMENT COLUMN string_col '修改后的列注释';

-- 删除表
DROP TABLE IF EXISTS dbname.temp_table;

-- 删除视图
DROP VIEW IF EXISTS dbname.example_view;

-- 删除字典
DROP DICTIONARY IF EXISTS dbname.example_dict;

-- 删除数据库
DROP DATABASE IF EXISTS dbname;