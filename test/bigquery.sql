-- 创建包含所有基本数据类型的表
CREATE OR REPLACE TABLE `project_id.dataset_id.basic_data_types` (
    id INT64 OPTIONS(description="唯一标识符"),
    int64_col INT64,
    int32_col INT32,
    int16_col INT16,
    int8_col INT8,
    float64_col FLOAT64,
    float32_col FLOAT32,
    numeric_col NUMERIC,
    bignumeric_col BIGNUMERIC,
    bool_col BOOL,
    string_col STRING,
    bytes_col BYTES,
    date_col DATE,
    datetime_col DATETIME,
    time_col TIME,
    timestamp_col TIMESTAMP,
    geography_col GEOGRAPHY,
    json_col JSON
) OPTIONS(
    description="包含所有基本数据类型的表",
    labels=[("category", "example")]
);

-- 创建包含数组和结构体的表
CREATE OR REPLACE TABLE `project_id.dataset_id.complex_data_types` (
    id INT64,
    int_array ARRAY<INT64>,
    string_array ARRAY<STRING>,
    struct_col STRUCT<
        name STRING,
        age INT64,
        address STRUCT<
            street STRING,
            city STRING,
            zip STRING
        >
    >,
    array_of_structs ARRAY<STRUCT<key STRING, value STRING>>,
    nested_array ARRAY<ARRAY<INT64>>,
    timestamp_range STRUCT<start TIMESTAMP, end TIMESTAMP>
) OPTIONS(
    description="包含复杂数据类型的表"
);

-- 创建分区表和聚簇表
CREATE OR REPLACE TABLE `project_id.dataset_id.partitioned_clustered` (
    transaction_id INT64,
    user_id INT64,
    transaction_date DATE,
    amount NUMERIC,
    category STRING,
    details JSON
)
PARTITION BY DATE_TRUNC(transaction_date, MONTH)
CLUSTER BY category, user_id
OPTIONS(
    description="按月分区并按类别和用户ID聚簇的表",
    require_partition_filter=true
);

-- 创建外部表（连接Google Cloud Storage）
CREATE OR REPLACE EXTERNAL TABLE `project_id.dataset_id.external_gcs_data`
OPTIONS (
    format = 'PARQUET',
    uris = ['gs://your-bucket/path/to/file/*.parquet'],
    hive_partition_uri_prefix = 'gs://your-bucket/path/to/',
    require_hive_partition_filter = false
) AS
SELECT
    1 AS id,
    'test' AS name,
    3.14 AS value;

-- 创建物化视图
CREATE MATERIALIZED VIEW `project_id.dataset_id.materialized_view`
OPTIONS(
    enable_refresh=true,
    refresh_interval_minutes=30
) AS
SELECT
    DATE_TRUNC(date_col, MONTH) AS month,
    COUNT(*) AS row_count,
    AVG(float64_col) AS avg_value
FROM `project_id.dataset_id.basic_data_types`
GROUP BY 1;

-- 创建包含时间序列数据的表
CREATE OR REPLACE TABLE `project_id.dataset_id.time_series` (
    event_timestamp TIMESTAMP,
    event_name STRING,
    user_id INT64,
    metrics STRUCT<
        value FLOAT64,
        unit STRING,
        tags ARRAY<STRING>
    >,
    dimensions JSON
)
PARTITION BY TIMESTAMP_TRUNC(event_timestamp, DAY)
CLUSTER BY event_name, user_id
OPTIONS(
    description="时间序列数据表",
    expiration_timestamp=TIMESTAMP_ADD(CURRENT_TIMESTAMP(), INTERVAL 365 DAY)
);

-- 创建包含默认值和生成列的表
CREATE OR REPLACE TABLE `project_id.dataset_id.default_generated` (
    id INT64,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP(),
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP(),
    data STRING,
    data_hash STRING GENERATED ALWAYS AS (TO_HEX(SHA256(data))) STORED,
    is_active BOOL DEFAULT TRUE,
    metadata JSON DEFAULT JSON '{"version": 1}'
);

-- 插入测试数据到基本类型表
INSERT INTO `project_id.dataset_id.basic_data_types` (
    id, int64_col, int32_col, int16_col, int8_col,
    float64_col, float32_col, numeric_col, bignumeric_col, bool_col,
    string_col, bytes_col, date_col, datetime_col, time_col,
    timestamp_col, geography_col, json_col
) VALUES (
             1, 9223372036854775807, 2147483647, 32767, 127,
             1.7976931348623157E308, 3.4028235E38,
             NUMERIC '99999999999999999999999999999.999999999',
             BIGNUMERIC '578960446186580977117854925043439539266.34992332820282019728792003956564819967',
             TRUE,
             '这是一个字符串',
             b'这是一个bytes字段',
             CURRENT_DATE(),
             CURRENT_DATETIME(),
             CURRENT_TIME(),
             CURRENT_TIMESTAMP(),
             ST_GEOGFROMTEXT('POINT(-122.0838 37.4230)'),
             JSON '{"name": "John", "age": 30, "city": "New York"}'
         );

-- 插入复杂数据类型
INSERT INTO `project_id.dataset_id.complex_data_types` (
    id, int_array, string_array, struct_col, array_of_structs, nested_array, timestamp_range
) VALUES (
             1,
             [1, 2, 3, 4, 5],
             ['apple', 'banana', 'cherry'],
             STRUCT(
                     'John Doe' AS name,
                     35 AS age,
                     STRUCT(
                             '123 Main St' AS street,
                             'Anytown' AS city,
                             '12345' AS zip
                     ) AS address
             ),
             [
             STRUCT('color' AS key, 'red' AS value),
             STRUCT('size' AS key, 'large' AS value)
                 ],
             [[1, 2], [3, 4], [5, 6]],
             STRUCT(
                     TIMESTAMP_SUB(CURRENT_TIMESTAMP(), INTERVAL 1 HOUR) AS start,
                     CURRENT_TIMESTAMP() AS end
             )
         );

-- 创建授权视图
CREATE OR REPLACE VIEW `project_id.dataset_id.secured_view`
OPTIONS(
    description="安全视图，限制数据访问",
    privacy_policy={'aggregation_threshold': 5}
) AS
SELECT
    user_id,
    COUNT(*) AS transaction_count,
    SUM(amount) AS total_amount
FROM `project_id.dataset_id.partitioned_clustered`
WHERE category = 'books'
GROUP BY user_id
HAVING COUNT(*) > 5;

-- 创建JavaScript UDF
CREATE OR REPLACE FUNCTION `project_id.dataset_id.parse_json_key`(json STRING, key STRING)
RETURNS STRING
LANGUAGE js AS """
    try {
        const obj = JSON.parse(json);
        return obj[key] || null;
    } catch (e) {
        return null;
    }
""";

-- 创建表函数（TVF）
CREATE OR REPLACE TABLE FUNCTION `project_id.dataset_id.filter_by_date`(
    start_date DATE,
    end_date DATE
) AS
SELECT *
FROM `project_id.dataset_id.time_series`
WHERE DATE(event_timestamp) BETWEEN start_date AND end_date;

-- 创建存储过程
CREATE OR REPLACE PROCEDURE `project_id.dataset_id.update_analytics`(IN min_date DATE)
BEGIN
    -- 删除旧数据
DELETE FROM `project_id.dataset_id.analytics_summary`
WHERE date < min_date;

-- 插入新数据
INSERT INTO `project_id.dataset_id.analytics_summary`
SELECT
    DATE_TRUNC(event_timestamp, DAY) AS date,
        event_name,
        COUNT(*) AS event_count,
        COUNT(DISTINCT user_id) AS unique_users
FROM `project_id.dataset_id.time_series`
WHERE DATE(event_timestamp) >= min_date
GROUP BY 1, 2;
END;
