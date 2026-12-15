export interface DbnameBasicTable {
  col_tinyint?: number; // 1字节整数(-128~127)
  col_smallint?: number; // 2字节整数(-32768~32767)
  col_int?: number; // 4字节整数(-2147483648~2147483647)
  col_bigint?: number; // 8字节整数(-9223372036854775808~9223372036854775807)
  col_float?: number; // 4字节单精度浮点数
  col_double?: number; // 8字节双精度浮点数
  col_decimal?: number; // 精确小数(10,2)
  col_boolean?: boolean; // TRUE/FALSE
  col_string?: string; // 不限长度字符串
  col_varchar?: string; // 变长字符串(1-65535)
  col_char?: string; // 定长字符串(1-255)
  col_date?: string; // 日期(YYYY-MM-DD)
  col_timestamp?: string; // 时间戳(YYYY-MM-DD HH:MM:SS.fffffffff)
  col_interval?: any; // 时间间隔
  col_binary?: Uint8Array; // 二进制数据
  col_array?: string[]; // 字符串数组
  col_map?: Record<string, number>; // 字符串到整数的映射
  col_struct?: { name: string; age: number; address: string }; // 结构体
  col_union?: number | string | boolean; // 联合类型
}

export interface DbnameExternalTable {
  id?: number;
  name?: string;
  value?: number;
  tags?: string[];
  metadata?: Record<string, string>;
}

export interface DbnamePartitionedTable {
  user_id?: number;
  event_name?: string;
  event_value?: number;
  device_info?: Record<string, string>;
}

export interface DbnameLikeTable {
  col_tinyint?: number; // 1字节整数(-128~127)
  col_smallint?: number; // 2字节整数(-32768~32767)
  col_int?: number; // 4字节整数(-2147483648~2147483647)
  col_bigint?: number; // 8字节整数(-9223372036854775808~9223372036854775807)
  col_float?: number; // 4字节单精度浮点数
  col_double?: number; // 8字节双精度浮点数
  col_decimal?: number; // 精确小数(10,2)
  col_boolean?: boolean; // TRUE/FALSE
  col_string?: string; // 不限长度字符串
  col_varchar?: string; // 变长字符串(1-65535)
  col_char?: string; // 定长字符串(1-255)
  col_date?: string; // 日期(YYYY-MM-DD)
  col_timestamp?: string; // 时间戳(YYYY-MM-DD HH:MM:SS.fffffffff)
  col_interval?: any; // 时间间隔
  col_binary?: Uint8Array; // 二进制数据
  col_array?: string[]; // 字符串数组
  col_map?: Record<string, number>; // 字符串到整数的映射
  col_struct?: { name: string; age: number; address: string }; // 结构体
  col_union?: number | string | boolean; // 联合类型
}

export interface DbnameTransactionalTable {
  txn_id?: number;
  account_id?: number;
  amount?: number;
  txn_time?: string;
  status?: string;
}

export interface DbnameTempTable {
  session_id?: string;
  user_data?: string;
  expires_at?: string;
}

export interface DbnameDynamicPartitionTable {
  id?: number;
  name?: string;
  value?: number;
}

export interface DbnameCustomSerdeTable {
  log_time?: string;
  log_level?: string;
  message?: string;
  metadata?: Record<string, string>;
}

export interface DbnameHbaseTable {
  value?: string;
}

export interface DbnameJsonTable {
  id?: number;
  json_data?: string;
}

export interface DbnameOrcIndexedTable {
  id?: number;
  name?: string;
  value?: number;
  tags?: string[];
}

export interface DbnameParquetTable {
  id?: number;
  event_time?: string;
  metric_value?: number;
  dimensions?: Record<string, string>;
}

export interface DbnameRcfileTable {
  id?: number;
  data?: string;
  values?: number[];
}

export interface DbnameSequencefileTable {
  value?: string;
}

export interface DbnameCustomFormatTable {
  id?: number;
  data?: string;
}

export interface DbnameDataView {
  id?: number;
  name?: string;
  event_name?: string;
  event_value?: number;
}

export interface DbnameConstrainedTable {
  id: number;
  name: string;
  age?: number;
  email?: string;
  department_id?: number;
}
