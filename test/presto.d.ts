export interface DbnameBasicTable {
  tinyint_col?: number; // 1字节整数(-128~127)
  smallint_col?: number; // 2字节整数(-32768~32767)
  integer_col?: number; // 4字节整数(-2147483648~2147483647)
  bigint_col?: number; // 8字节整数(-9223372036854775808~9223372036854775807)
  real_col?: number; // 4字节单精度浮点数
  double_col?: number; // 8字节双精度浮点数
  decimal_col?: number; // 精确小数(10,2)
  boolean_col?: boolean; // TRUE/FALSE
  varchar_col?: string; // 变长字符串(最大65535)
  char_col?: string; // 定长字符串
  varbinary_col?: Buffer; // 变长二进制数据
  json_col?: any; // JSON数据
  date_col?: string; // 日期
  time_col?: string; // 时间(只含时间)
  timestamp_col?: string; // 时间戳(不含时区)
  timestamp_with_timezone_col?: string; // 带时区时间戳
  interval_year_to_month_col?: string; // 年月间隔
  interval_day_to_second_col?: string; // 日时间隔
  array_col?: string[]; // 字符串数组
  map_col?: { [key: string]: number }; // 字符串到整数的映射
  row_col?: { name: string; age: number; address: { street: string; city: string } }; // 行类型
  ipaddress_col?: string; // IP地址
  uuid_col?: string; // UUID
  dt?: string; // 分区列
}

export interface DbnameHiveExternalTable {
  id?: number;
  name?: string;
  value?: number;
  category?: string;
}

export interface DbnameExampleView {
  id?: number;
  name?: string;
  value?: number;
  date_col?: string;
  year?: any;
}

export interface TempView {
  tinyint_col?: number; // 1字节整数(-128~127)
  smallint_col?: number; // 2字节整数(-32768~32767)
  integer_col?: number; // 4字节整数(-2147483648~2147483647)
  bigint_col?: number; // 8字节整数(-9223372036854775808~9223372036854775807)
  real_col?: number; // 4字节单精度浮点数
  double_col?: number; // 8字节双精度浮点数
  decimal_col?: number; // 精确小数(10,2)
  boolean_col?: boolean; // TRUE/FALSE
  varchar_col?: string; // 变长字符串(最大65535)
  char_col?: string; // 定长字符串
  varbinary_col?: Buffer; // 变长二进制数据
  json_col?: any; // JSON数据
  date_col?: string; // 日期
  time_col?: string; // 时间(只含时间)
  timestamp_col?: string; // 时间戳(不含时区)
  timestamp_with_timezone_col?: string; // 带时区时间戳
  interval_year_to_month_col?: string; // 年月间隔
  interval_day_to_second_col?: string; // 日时间隔
  array_col?: string[]; // 字符串数组
  map_col?: { [key: string]: number }; // 字符串到整数的映射
  row_col?: { name: string; age: number; address: { street: string; city: string } }; // 行类型
  ipaddress_col?: string; // IP地址
  uuid_col?: string; // UUID
  dt?: string; // 分区列
}

export interface DbnameJdbcTable {
  id?: number;
  name?: string;
  created_date?: string;
}

export interface DbnamePartitionedTable {
  id?: number;
  name?: string;
  value?: number;
  category?: string;
}

export interface DbnameBucketedTable {
  user_id?: number;
  event_name?: string;
  event_time?: string;
  event_value?: number;
}
