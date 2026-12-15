export interface DbnameBasicDataTypes {
  tinyint_col?: number; // 1字节整数，范围-128到127
  smallint_col?: number; // 2字节整数，范围-32768到32767
  int_col?: number; // 4字节整数，范围-2147483648到2147483647
  bigint_col?: number; // 8字节整数，范围-9223372036854775808到9223372036854775807
  float_col?: number; // 4字节单精度浮点数
  double_col?: number; // 8字节双精度浮点数
  decimal_col?: number; // 精确数值，10位总精度，2位小数
  boolean_col?: boolean; // TRUE或FALSE
  char_col?: string; // 固定长度字符串
  varchar_col?: string; // 可变长度字符串
  string_col?: string; // 不限长度字符串
  date_col?: string; // 日期，格式YYYY-MM-DD
  timestamp_col?: string; // 时间戳，包含日期和时间
  binary_col?: Buffer; // 二进制数据
  array_col?: string[]; // 字符串数组
  map_col?: Record<string, number>; // 键值对映射
  struct_col?: { name: string; age: number; address: string }; // 结构体
}

export interface DbnameJsonData {
  id?: number;
  document?: string; // 原始JSON字符串
  json_struct?: { name: string; age: number; address: { street: string; city: string; zip: string }; phones: any; is_active: boolean }; // 解析后的JSON结构
  metadata?: Record<string, string>;
}

export interface DbnamePartitionedData {
  id?: number;
  event_name?: string;
  value?: number;
  user_id?: string;
  device_info?: { os: string; version: string; model: string };
}

export interface DbnameCsvData {
  id?: number;
  product_name?: string;
  category?: string;
  price?: number;
  in_stock?: boolean;
  last_updated?: string;
}

export interface DbnameOrcData {
  transaction_id?: string;
  customer_id?: number;
  items?: { product_id: string; quantity: number; price: number }[];
  payment_method?: string;
  transaction_time?: string;
  metadata?: Record<string, string>;
}

export interface DbnameCombinedView {
  id?: number;
  description?: string;
  user_name?: any;
  event_name?: string;
  value?: number;
}

export interface TempSessionData {
  session_id?: string;
  user_data?: string;
  expires_at?: string;
}

export interface DbnameIcebergTable {
  id?: number;
  data?: string;
  created_at?: string;
  metadata?: Record<string, string>;
}

export interface DbnameSalesSummaryMv {
  month?: any;
  payment_method?: string;
  transaction_count?: any;
  total_sales?: any;
}
