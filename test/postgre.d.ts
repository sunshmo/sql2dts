export interface NumericTypes {
  id: number;
  small_int_column?: number;
  integer_column?: number;
  big_int_column?: number;
  decimal_column?: number;
  numeric_column?: number;
  real_column?: number;
  double_column?: number;
  serial_column?: number;
  bigserial_column?: number;
}

export interface CharacterTypes {
  id: number;
  char_column?: string;
  varchar_column?: string;
  text_column?: string;
  name_column?: any;
  bytea_column?: Buffer;
}

export interface DatetimeTypes {
  id: number;
  date_column?: string;
  time_column?: string;
  timestamp_column?: string;
  timestamp_tz_column?: string;
  interval_column?: string;
  time_tz_column?: string;
}

export interface BooleanTypes {
  id: number;
  boolean_column?: boolean;
  flag?: boolean;
}

export interface GeometricTypes {
  id: number;
  point_column?: any;
  line_column?: any;
  lseg_column?: any;
  box_column?: any;
  path_column?: any;
  polygon_column?: any;
  circle_column?: any;
}

export interface NetworkTypes {
  id: number;
  cidr_column?: any;
  inet_column?: any;
  macaddr_column?: any;
  macaddr8_column?: any;
}

export interface BitstringTypes {
  id: number;
  bit_column?: string;
  bit_varying_column?: string;
}

export interface TextsearchTypes {
  id: number;
  tsvector_column?: any;
  tsquery_column?: any;
}

export interface UuidTypes {
  id: number;
  uuid_column?: string;
}

export interface XmlJsonTypes {
  id: number;
  xml_column?: any;
  json_column?: any;
  jsonb_column?: any;
}

export interface ArrayTypes {
  id: number;
  int_array?: number[];
  text_array?: string[];
  date_array?: string[];
  nested_array?: number[];
}

export interface RangeTypes {
  id: number;
  int4_range?: any;
  int8_range?: any;
  num_range?: any;
  ts_range?: any;
  tstz_range?: any;
  date_range?: any;
}

export interface CompositeTypes {
  id: number;
  item_column?: any;
}

export interface EnumTypes {
  id: number;
  current_mood?: 'sad' | 'ok' | 'happy';
}

export interface MoneyTypes {
  id: number;
  money_column?: number;
}

export interface PgLsnTypes {
  id: number;
  lsn_column?: any;
}

export interface TxidSnapshotTypes {
  id: number;
  snapshot_column?: any;
}
