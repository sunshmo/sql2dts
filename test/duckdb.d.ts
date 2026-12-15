export interface DbnameBasicTable {
  id: number;
  tiny_int?: number;
  small_int?: number;
  integer_int?: number;
  big_int?: number;
  huge_int?: number;
  utiny_int?: number;
  usmall_int?: number;
  uinteger_int?: number;
  ubig_int?: number;
  float_32?: number;
  float_64?: number;
  decimal_num?: number;
  varchar_col?: string;
  char_col?: string;
  text_col?: string;
  blob_col?: Uint8Array;
  bit_col?: any;
  bool_col?: boolean;
  date_col?: string;
  time_col?: string;
  timestamp_col?: string;
  timestamp_s_col?: string;
  timestamp_ms_col?: string;
  timestamp_ns_col?: string;
  interval_col?: string;
  uuid_col?: string;
  json_col?: any;
  point_col?: any;
  linestring_col?: any;
  polygon_col?: any;
  int_list?: number[];
  text_list?: string[];
  nested_list?: number[];
  struct_col?: { name: string; age: number; address: { street: string; city: string } };
  computed_col?: any;
  new_column?: string;
}

export interface TempTable {
  id?: number;
  data?: string;
  created_at?: string;
}

export interface DbnameCtasTable {
  id?: number;
  varchar_col?: string;
  date_col?: string;
  customer_info?: any;
}

export interface DbnameExampleView {
  id?: number;
  varchar_col?: string;
  year?: any;
  customer_name?: any;
}

export interface DbnameMaterializedView {
  date_col?: string;
  row_count?: any;
  avg_value?: any;
}

export interface DbnameMemoryTable {
  id?: number;
  data?: string;
}

export interface DbnamePartitionedTable {
  id?: number;
  region?: string;
  value?: number;
  event_date?: string;
}
