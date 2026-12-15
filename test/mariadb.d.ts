export interface User {
  id: string;
  username: string;
  password: string;
  telephone?: string;
  email: string;
  createdAt?: string;
  updatedAt?: string;
  deleted?: number;
  deletedAt?: string;
}

export interface Session {
  id: string;
  name: string;
  userId: string;
  updatedUserId?: string;
  createdAt?: string;
  updatedAt?: string;
  deleted?: number;
  deletedAt?: string;
}

export interface Message {
  id: string;
  content: string;
  role: 'assistant' | 'user';
  sessionId: string;
  userId: string;
  createdAt?: string;
  updatedAt?: string;
  deleted?: number;
  deletedAt?: string;
}

export interface Project {
  id: string;
  name: string;
  userId: string;
  updatedUserId?: string;
  createdAt?: string;
  updatedAt?: string;
  deleted?: number;
  deletedAt?: string;
}

export interface ProjectDir {
  id: string;
  name: string;
  userId: string;
  updatedUserId?: string;
  parentId?: string;
  createdAt?: string;
  updatedAt?: string;
  deleted?: number;
  deletedAt?: string;
}

export interface ProjectFile {
  id: string;
  name: string;
  content?: string;
  dirId: string;
  userId: string;
  updatedUserId?: string;
  createdAt?: string;
  updatedAt?: string;
  deleted?: number;
  deletedAt?: string;
}

export interface Crawler {
  id: string;
  url: string;
  messageId: string;
  createdAt?: string;
  deleted?: number;
  deletedAt?: string;
}

export interface File {
  id: string;
  filename: string;
  filepath: string;
  destName: string;
  userId: string;
  createdAt?: string;
  updatedAt?: string;
  deleted?: number;
  deletedAt?: string;
}

export interface MessageFile {
  id: string;
  messageId: string;
  fileId: string;
}
