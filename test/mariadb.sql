-- MySQL dump 10.13  Distrib 8.0.41, for Linux (x86_64)
--
-- Host: localhost   Database: docs_hub
-- ------------------------------------------------------
-- Server version	8.0.41


CREATE DATABASE IF NOT EXISTS docs_hub
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

USE docs_hub;


-- SET FOREIGN_KEY_CHECKS = 0;
-- DROP TABLE IF EXISTS `project_dir`;
-- DROP TABLE IF EXISTS `project_file`;
-- DROP TABLE IF EXISTS `project`;
-- DROP TABLE IF EXISTS `message_file`;
-- DROP TABLE IF EXISTS `crawler`;
-- DROP TABLE IF EXISTS `message`;
-- DROP TABLE IF EXISTS `file`;
-- DROP TABLE IF EXISTS `session`;
-- DROP TABLE IF EXISTS `user`;
-- SET FOREIGN_KEY_CHECKS = 1;


--
-- Table structure for table `user`
--

DROP TABLE IF EXISTS `user`;
CREATE TABLE `user` (
                        `id` CHAR(36) NOT NULL,
                        `username` varchar(100) NOT NULL,
                        `password` varchar(255) NOT NULL,
                        `telephone` varchar(100) NOT NULL DEFAULT '',
                        `email` varchar(255) NOT NULL,
                        `createdAt` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
                        `updatedAt` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
                        `deleted` TINYINT(1) DEFAULT 0,
                        `deletedAt` datetime(6) DEFAULT NULL,

                        PRIMARY KEY (`id`),
    -- 明确命名唯一约束
                        CONSTRAINT uk_user_name UNIQUE (`username`),
                        CONSTRAINT uk_user_telephone UNIQUE (`telephone`),
                        CONSTRAINT uk_user_email UNIQUE (`email`),

    -- 为常用查询字段添加索引
                        INDEX idx_user_telephone (telephone),
                        INDEX idx_user_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `user`
--

LOCK TABLES `user` WRITE;
INSERT INTO `user` VALUES ('d8440871-fbef-459c-83de-b421a4d396d9','admin','admin','','sunsilently@outlook.com','2025-03-27 08:40:37.944242','2025-03-27 08:40:37.944242',0,null);
UNLOCK TABLES;

--
-- Table structure for table `session`
--

DROP TABLE IF EXISTS `session`;
CREATE TABLE `session` (
                           `id` CHAR(36) NOT NULL,
                           `name` varchar(255) NOT NULL,
                           `userId` CHAR(36) NOT NULL,
                           `updatedUserId` CHAR(36) DEFAULT NULL,
                           `createdAt` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
                           `updatedAt` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
                           `deleted` TINYINT(1) DEFAULT 0,
                           `deletedAt` datetime(6) DEFAULT NULL,

                           PRIMARY KEY (`id`),
                           CONSTRAINT fk_session_creator FOREIGN KEY (`userId`) REFERENCES `user` (`id`),
                           CONSTRAINT fk_session_updater FOREIGN KEY (`updatedUserId`) REFERENCES `user` (`id`),

                           INDEX idx_session_user (`userId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `session`
--

LOCK TABLES `session` WRITE;
UNLOCK TABLES;

--
-- Table structure for table `message`
--

DROP TABLE IF EXISTS `message`;
CREATE TABLE `message` (
                           `id` CHAR(36) NOT NULL,
                           `content` longtext NOT NULL,
                           `role` enum('assistant','user') NOT NULL,
                           `sessionId` CHAR(36) NOT NULL,
                           `userId` CHAR(36) NOT NULL,
                           `createdAt` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
                           `updatedAt` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
                           `deleted` TINYINT(1) DEFAULT 0,
                           `deletedAt` datetime(6) DEFAULT NULL,
                           PRIMARY KEY (`id`),
    -- 明确命名外键约束
                           CONSTRAINT fk_message_user FOREIGN KEY (`userId`) REFERENCES `user` (`id`),
                           CONSTRAINT fk_message_session FOREIGN KEY (`sessionId`) REFERENCES `session` (`id`),
    -- 添加索引以提高查询性能
                           INDEX idx_message_session (sessionId),
                           INDEX idx_message_user (userId),
                           INDEX idx_message_created_at (updatedAt)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `message`
--

LOCK TABLES `message` WRITE;
UNLOCK TABLES;

--
-- Table structure for table `project`
--

DROP TABLE IF EXISTS `project`;
CREATE TABLE `project` (
                           `id` CHAR(36) NOT NULL,
                           `name` varchar(255) NOT NULL,
                           `userId` CHAR(36) NOT NULL,
                           `updatedUserId` CHAR(36) DEFAULT NULL,
                           `createdAt` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
                           `updatedAt` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
                           `deleted` TINYINT(1) DEFAULT 0,
                           `deletedAt` datetime(6) DEFAULT NULL,
                           PRIMARY KEY (`id`),
                           CONSTRAINT uk_project_name UNIQUE (`name`),
                           CONSTRAINT fk_project_creator FOREIGN KEY (`userId`) REFERENCES `user` (`id`),
                           CONSTRAINT fk_project_updater FOREIGN KEY (`updatedUserId`) REFERENCES `user` (`id`),
                           INDEX idx_project_user (`userId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `project`
--

LOCK TABLES `project` WRITE;
UNLOCK TABLES;

--
-- Table structure for table `project_dir`
--

DROP TABLE IF EXISTS `project_dir`;
CREATE TABLE `project_dir` (
                               `id` CHAR(36) NOT NULL,
                               `name` varchar(255) NOT NULL,
                               `userId` CHAR(36) NOT NULL,
                               `updatedUserId` CHAR(36) DEFAULT NULL,
                               `parentId` CHAR(36) DEFAULT NULL,
                               `createdAt` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
                               `updatedAt` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
                               `deleted` TINYINT(1) DEFAULT 0,
                               `deletedAt` datetime(6) DEFAULT NULL,
                               PRIMARY KEY (`id`),
                               CONSTRAINT fk_project_dir_creator FOREIGN KEY (`userId`) REFERENCES `user` (`id`),
                               CONSTRAINT fk_project_dir_updater FOREIGN KEY (`updatedUserId`) REFERENCES `user` (`id`),
                               INDEX idx_project_dir_user (`userId`),
                               INDEX idx_project_dir_name (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `project_dir`
--

LOCK TABLES `project_dir` WRITE;
UNLOCK TABLES;

--
-- Table structure for table `project_file`
--

DROP TABLE IF EXISTS `project_file`;
CREATE TABLE `project_file` (
                                `id` CHAR(36) NOT NULL,
                                `name` varchar(255) NOT NULL,
                                `content` longtext DEFAULT NULL,
                                `dirId` CHAR(36) NOT NULL,
                                `userId` CHAR(36) NOT NULL,
                                `updatedUserId` CHAR(36) DEFAULT NULL,
                                `createdAt` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
                                `updatedAt` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
                                `deleted` TINYINT(1) DEFAULT 0,
                                `deletedAt` datetime(6) DEFAULT NULL,
                                PRIMARY KEY (`id`),
                                CONSTRAINT fk_project_file_creator FOREIGN KEY (`userId`) REFERENCES `user` (`id`),
                                CONSTRAINT fk_project_file_updater FOREIGN KEY (`updatedUserId`) REFERENCES `user` (`id`),
                                INDEX idx_project_file_user (`userId`),
                                INDEX idx_project_file_dir (`dirId`),
                                INDEX idx_project_file_name (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `project_file`
--

LOCK TABLES `project_file` WRITE;
UNLOCK TABLES;

--
-- Table structure for table `crawler`
--

DROP TABLE IF EXISTS `crawler`;
CREATE TABLE `crawler` (
                           `id` CHAR(36) NOT NULL,
                           `url` varchar(255) NOT NULL,
                           `messageId` CHAR(36) NOT NULL,
                           `createdAt` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
                           `deleted` TINYINT(1) DEFAULT 0,
                           `deletedAt` datetime(6) DEFAULT NULL,
                           PRIMARY KEY (`id`),
                           CONSTRAINT fk_crawler_message FOREIGN KEY (`messageId`) REFERENCES `message` (`id`),
                           INDEX idx_crawler_message (`messageId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `crawler`
--

LOCK TABLES `crawler` WRITE;
UNLOCK TABLES;

--
-- Table structure for table `file`
--

DROP TABLE IF EXISTS `file`;
CREATE TABLE `file` (
                        `id` CHAR(36) NOT NULL,
                        `filename` varchar(255) NOT NULL,
                        `filepath` varchar(255) NOT NULL,
                        `destName` varchar(255) NOT NULL,
                        `userId` CHAR(36) NOT NULL,
                        `createdAt` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
                        `updatedAt` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
                        `deleted` TINYINT(1) DEFAULT 0,
                        `deletedAt` datetime(6) DEFAULT NULL,
                        PRIMARY KEY (`id`),
                        CONSTRAINT uk_file_dest_name UNIQUE (`destName`),
                        CONSTRAINT fk_file_creator FOREIGN KEY (`userId`) REFERENCES `user` (`id`),
                        INDEX idx_file_user (`userId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `file`
--

LOCK TABLES `file` WRITE;
UNLOCK TABLES;

--
-- Table structure for table `message_file`
--

DROP TABLE IF EXISTS `message_file`;
CREATE TABLE `message_file` (
                                `id` CHAR(36) NOT NULL,
                                `messageId` CHAR(36) NOT NULL,
                                `fileId` CHAR(36) NOT NULL,
                                PRIMARY KEY (`id`),
                                CONSTRAINT fk_mf_message FOREIGN KEY (`messageId`) REFERENCES `message` (`id`),
                                CONSTRAINT fk_mf_file FOREIGN KEY (`fileId`) REFERENCES `file` (`id`),
                                INDEX idx_message_file_message_id (`messageId`),
                                INDEX idx_message_file_file_id (`fileId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `message_file`
--

LOCK TABLES `message_file` WRITE;
UNLOCK TABLES;
