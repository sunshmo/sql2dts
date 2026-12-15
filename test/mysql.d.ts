export interface User {
  id: string; // 用户ID
  username: string; // 用户名
  password: string; // 加密密码
  email?: string; // 邮箱
  telephone?: string; // 手机号
  role?: 'user' | 'merchant' | 'admin'; // 用户角色：用户/商户/管理员
  avatar?: string; // 头像URL
  status?: 'active' | 'disabled'; // 账号状态
  createdAt?: string; // 注册时间
  updatedAt?: string; // 更新时间
  deleted?: number; // 软删除标记
}

export interface Merchant {
  id: string; // 商家ID
  name: string; // 商家名称
  contactName?: string; // 联系人姓名
  telephone?: string; // 联系电话
  email?: string; // 电子邮箱
  province?: string; // 省份
  city?: string; // 城市
  district?: string; // 区/县
  town?: string; // 城镇/街道
  address?: string; // 店铺地址
  description?: string; // 商家简介
  petCount?: number; // 当前宠物库存数量
  rating?: number; // 商家评分（5分制）
  status?: 'active' | 'suspended'; // 商家状态：启用/停用
  createdAt?: string; // 创建时间
  updatedAt?: string; // 更新时间
  deleted?: number; // 软删除标记
}

export interface Pet {
  id: string; // 宠物ID
  merchantId: string; // 所属商家ID
  name: string; // 宠物名称
  species: string; // 物种，例如 dog/cat/hamster
  breed?: string; // 品种，例如金丝熊、萨摩耶
  age?: number; // 年龄（单位：岁，可带小数）
  gender?: 'male' | 'female' | 'unknown'; // 性别
  color?: string; // 颜色描述
  price?: number; // 标价
  status?: 'available' | 'reserved' | 'sold' | 'disabled'; // 状态：可售/预定/已售/下架
  healthStatus?: string; // 健康状态描述
  vaccinated?: number; // 是否已接种疫苗
  description?: string; // 详细描述
  createdAt?: string; // 创建时间
  updatedAt?: string; // 更新时间
  deleted?: number; // 软删除标记
}

export interface PetImage {
  id: string; // 宠物图片id
  filename: string; // 文件名
  filepath: string; // 文件存储路径
  destination: string; // 描述
  petId: string; // 宠物id
  createdAt?: string; // 创建时间
  deleted?: number; // 是否删除，1表示删除，0表示未删除
  deletedAt?: string; // 删除时间
}

export interface Log {
  id: string; // 日志编号
  content: string; // 日志内容
  api: string; // 请求的api
  method: string; // 请求方法
  params?: string; // 请求参数
  href: string; // 访问地址
  ip: string; // 用户ip
  userId: string; // 用户id
  createdAt?: string; // 创建时间
}

export interface Order {
  id: string; // 订单id
  petId: string; // 订单对应的宠物id
  userId: string; // 订单对应的用户id
  orderDate?: string; // 订单创建时间
  status?: 'pending' | 'paid' | 'shipped' | 'delivered' | 'cancelled'; // 状态
  totalPrice: number; // 总价
  shippingAddress: string; // 地址
}

export interface Notification {
  id: string;
  userId: string; // 通知到哪个用户
  message: string; // 消息内容
  type?: 'info' | 'warning' | 'error' | 'success'; // 通知类型
  read?: number; // 1是否已读，0是未读
  createdAt?: string; // 创建时间
}

export interface Province {
  id: string; // 省份编码
  name: string; // 名称
}

export interface City {
  id: string; // 城市编码
  name: string; // 名称
  provinceId: string; // 省份编码
}

export interface District {
  id: string; // 区/县编码
  name: string; // 名称
  cityId: string; // 城市编码
}

export interface Town {
  id: string; // 乡镇/街道编码
  name: string; // 名称
  districtId: string; // 城市编码
}
