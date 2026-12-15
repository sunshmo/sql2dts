export interface DbnameBasicTable {
  id: number;
  int_col?: number;
  small_int_col?: number;
  float_col?: number;
  numeric_col?: number;
  bool_col?: boolean;
  string_col?: string;
  fixed_string_col?: string;
  bytes_col?: Buffer;
  date_col?: string;
  timestamp_col?: string;
  int_array_col?: number[];
  string_array_col?: string[];
  bool_array_col?: boolean[];
  timestamp_array_col?: string[];
  json_col?: string;
  last_updated: string;
}

export interface DbnameRelatedTable {
  related_id: number;
  basic_id: number;
  description?: string;
  created_at: string;
}

export interface DbnameIndexedTable {
  user_id: number;
  username: string;
  email?: string;
  signup_date?: string;
  active?: boolean;
}

export interface DbnameInterleavedTable {
  basic_id: number;
  interleaved_id: number;
  data?: string;
  created_at: string;
}

export interface DbnameActiveUsers {
  user_id: number;
  username: string;
  email?: string;
}

export interface DbnameGeneratedColumnsTable {
  id: number;
  first_name?: string;
  last_name?: string;
  full_name?: string;
  birth_date?: string;
  age?: number;
}

export interface DbnameDefaultValuesTable {
  id: number;
  name?: string;
  created_at?: string;
  is_active?: boolean;
  counter?: number;
}

export interface DbnameTtlTable {
  id: number;
  data?: string;
  expire_time: string;
}
