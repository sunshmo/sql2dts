/**
 * 包含所有ClickHouse数据类型的表
 * ENGINE = MergeTree
 * ORDER BY (int32_col, date_col)
 * SETTINGS index_granularity = 8192
 */
export interface BasicTable {
  int8_col: number; // 8位有符号整数(-128~127)
  int16_col: number; // 16位有符号整数(-32768~32767)
  int32_col: number; // 32位有符号整数(-2147483648~2147483647)
  int64_col: number; // 64位有符号整数(-9223372036854775808~9223372036854775807)
  int128_col: number; // 128位有符号整数
  int256_col: number; // 256位有符号整数
  uint8_col: number; // 8位无符号整数(0~255)
  uint16_col: number; // 16位无符号整数(0~65535)
  uint32_col: number; // 32位无符号整数(0~4294967295)
  uint64_col: number; // 64位无符号整数(0~18446744073709551615)
  uint128_col: number; // 128位无符号整数
  uint256_col: number; // 256位无符号整数
  float32_col: number; // 32位浮点数(单精度)
  float64_col: number; // 64位浮点数(双精度)
  decimal32_col: number; // 32位十进制数(精度4)
  decimal64_col: number; // 64位十进制数(精度8)
  decimal128_col: number; // 128位十进制数(精度18)
  decimal256_col: number; // 256位十进制数(精度38)
  bool_col: boolean; // 布尔值(true/false)
  string_col: string; // 修改后的列注释
  fixedstring_col: string; // 固定长度字符串(10字节)
  uuid_col: string; // UUID类型
  date_col: string; // 日期(1970-01-01~2106-02-07)
  date32_col: string; // 扩展日期(1900-01-01~2299-12-31)
  datetime_col: string; // 时间戳(精度秒)
  datetime64_col: string; // 高精度时间戳(毫秒)
  enum8_col: 'a' | 'b' | 'c'; // 8位枚举
  enum16_col: string; // 16位枚举
  int_array_col: number[]; // 整数数组
  string_array_col: string[]; // 字符串数组
  nested_array_col: number[][]; // 嵌套数组
  tuple_col: [number, string, number]; // 元组类型
  nested_col: { id: number; name: string; value: number }[]; // 嵌套数据结构
  map_col: { [key: string]: number }; // 键值对映射
  ipv4_col: string; // IPv4地址
  ipv6_col: string; // IPv6地址
  geo_point_col: any; // 地理点坐标
  geo_ring_col: any; // 地理环
  geo_polygon_col: any; // 地理多边形
  geo_multi_polygon_col: any; // 地理多多边形
  low_cardinality_col: string; // 低基数字符串
  nullable_int_col: number | null; // 可空整数
  nullable_string_col: string | null; // 可空字符串
  aggregate_function_col: any; // 聚合函数状态
  materialized_col: number; // 物化列
  alias_col: any; // 别名列
  default_col: string; // 默认值列
  expr_default_col: string; // 表达式默认值
  new_col: string;
}

/**
 * ENGINE = ReplicatedMergeTree
 * ORDER BY (id, event_time)
 * SETTINGS index_granularity = 8192
 */
export interface ReplicatedTable {
  id: number;
  event_time: string;
  data: string;
}

/**
 * ENGINE = Distributed
 */
export interface DistributedTable {
  id: number;
  user_id: number;
  event_date: string;
  value: number;
}

/**
 * 内存表，服务重启后数据丢失
 * ENGINE = Memory
 */
export interface MemoryTable {
  id: number;
  name: string;
  value: number;
}

/**
 * ENGINE = TinyLog
 */
export interface TinylogTable {
  id: number;
  message: string;
}

/**
 * ENGINE = Log
 */
export interface LogTable {
  id: number;
  data: string;
}

/**
 * ENGINE = StripeLog
 */
export interface StripelogTable {
  id: number;
  metrics: { name: string; value: number }[];
}

/**
 * ENGINE = MySQL
 */
export interface MysqlTable {
  id: number;
  name: string;
  created_at: string;
}

/**
 * ENGINE = PostgreSQL
 */
export interface PostgresqlTable {
  id: number;
  data: string;
  updated_at: string;
}

/**
 * ENGINE = Kafka
 * SETTINGS kafka_broker_list = 'kafka-broker:9092',
 */
export interface KafkaTable {
  id: number;
  message: string;
  timestamp: string;
}

export interface TempTable {
  id: number;
  data: string;
}

export interface ExampleView {
  user_id: number;
  event_date: any;
  event_count: any;
}

/**
 * ENGINE = Null
 */
export interface NullTable {
  id: number;
  data: string;
}

/**
 * ENGINE = File
 * SETTINGS path = '/path/to/file.csv'
 */
export interface FileTable {
  id: number;
  name: string;
  value: number;
}

/**
 * ENGINE = URL
 */
export interface UrlTable {
  id: number;
  data: string;
}

/**
 * ENGINE = S3
 */
export interface S3Table {
  id: number;
  name: string;
  value: number;
}

/**
 * ENGINE = Merge
 */
export interface MergeTable {
  id: number;
  data: string;
}

/**
 * ENGINE = Buffer
 */
export interface BufferTable {
  id: number;
  data: string;
  timestamp: string;
}

/**
 * ENGINE = Join
 */
export interface JoinTable {
  id: number;
  name: string;
}
