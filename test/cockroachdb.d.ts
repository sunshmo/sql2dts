/**
 * Index: idx_basic_table_date (date_col)
 * Index: idx_basic_table_varchar (varchar_col)
 */
export interface DbnameBasicTable {
  id: number;
  int_col?: number;
  smallint_col?: number;
  bigint_col?: number;
  decimal_col?: number;
  numeric_col?: number;
  real_col?: number;
  double_col?: number;
  varchar_col?: string;
  char_col?: string;
  text_col?: string;
  bytes_col?: Uint8Array;
  bool_col?: boolean;
  date_col?: string;
  time_col?: string;
  timestamp_col?: string;
  timestamptz_col?: string;
  interval_col?: string;
  inet_col?: string;
  uuid_col?: string;
  json_col?: any;
  int_array_col?: number[];
  text_array_col?: string[];
  bool_array_col?: boolean[];
  computed_col?: string;
  created_at?: string;
  updated_at?: string;
}

export interface DbnamePartitionedTable {
  id: number;
  region: string;
  event_time?: string;
  data?: any;
}

export interface TempTable {
  session_id?: string;
  user_data?: any;
  expires_at?: string;
}

export interface DbnameCtasTable {
  id?: number;
  varchar_col?: string;
  date_col?: string;
  name?: any;
  load_time?: any;
}

export interface DbnameLikeTable {
  id: number;
  int_col?: number;
  smallint_col?: number;
  bigint_col?: number;
  decimal_col?: number;
  numeric_col?: number;
  real_col?: number;
  double_col?: number;
  varchar_col?: string;
  char_col?: string;
  text_col?: string;
  bytes_col?: Uint8Array;
  bool_col?: boolean;
  date_col?: string;
  time_col?: string;
  timestamp_col?: string;
  timestamptz_col?: string;
  interval_col?: string;
  inet_col?: string;
  uuid_col?: string;
  json_col?: any;
  int_array_col?: number[];
  text_array_col?: string[];
  bool_array_col?: boolean[];
  computed_col?: string;
  created_at?: string;
  updated_at?: string;
}

export interface DbnameSpatialTable {
  id: number;
  name?: string;
  area?: any;
}

export interface DbnameSearchTable {
  id: number;
  title?: string;
  content?: string;
  search_index?: any;
}

export interface DbnameRelatedTable {
  related_id: number;
  basic_id?: number;
  description?: string;
  created_at?: string;
}

export interface DbnameMaterializedView {
  day?: any;
  row_count?: any;
  avg_value?: any;
}

export interface DbnameExampleView {
  id?: number;
  varchar_col?: string;
  year?: any;
  name?: any;
}

export interface TempView {
  id: number;
  int_col?: number;
  smallint_col?: number;
  bigint_col?: number;
  decimal_col?: number;
  numeric_col?: number;
  real_col?: number;
  double_col?: number;
  varchar_col?: string;
  char_col?: string;
  text_col?: string;
  bytes_col?: Uint8Array;
  bool_col?: boolean;
  date_col?: string;
  time_col?: string;
  timestamp_col?: string;
  timestamptz_col?: string;
  interval_col?: string;
  inet_col?: string;
  uuid_col?: string;
  json_col?: any;
  int_array_col?: number[];
  text_array_col?: string[];
  bool_array_col?: boolean[];
  computed_col?: string;
  created_at?: string;
  updated_at?: string;
}

export interface DbnameTtlTable {
  id: number;
  data?: any;
  expires_at?: string;
}

export interface DbnameJsonbTable {
  id: number;
  metadata?: any;
}

export interface DbnamePartialIndexTable {
  id: number;
  status?: string;
  data?: string;
}

export interface DbnameCoveringIndexTable {
  id: number;
  category?: string;
  value?: number;
}

export interface DbnameHashShardedTable {
  id: number;
  data?: string;
}

export interface DbnameCdcTable {
  id: number;
  name?: string;
  value?: number;
  updated_at?: string;
}
