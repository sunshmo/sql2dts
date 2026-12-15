export interface Users {
  user_id: string;
  username?: string;
  age?: number;
  height?: number;
  is_active?: boolean;
  registration_date?: string;
  last_login?: string;
  address?: { [key: string]: string };
  phone_numbers?: string[];
  skills?: string[];
  metadata?: Buffer;
  scores?: number[];
  login_history?: { [key: string]: string }[];
  coordinates?: [number, number]; // 元组
}

export interface UserByAge {
  user_id: string;
  username?: string;
  age?: number;
  height?: number;
  is_active?: boolean;
  registration_date?: string;
  last_login?: string;
  address?: { [key: string]: string };
  phone_numbers?: string[];
  skills?: string[];
  metadata?: Buffer;
  scores?: number[];
  login_history?: { [key: string]: string }[];
  coordinates?: [number, number]; // 元组
}
