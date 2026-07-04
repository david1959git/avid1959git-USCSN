-- USCSN Database Schema
-- Family Security Monitoring System
-- This file creates all necessary tables for the application

-- Create Database
CREATE DATABASE IF NOT EXISTS `uscsn_db` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `uscsn_db`;

-- ============================================
-- USERS TABLE
-- Stores family member information
-- ============================================
CREATE TABLE IF NOT EXISTS `users_table` (
  `id` INT AUTO_INCREMENT PRIMARY KEY COMMENT 'Unique user identifier',
  `name` VARCHAR(100) NOT NULL COMMENT 'Full name',
  `email` VARCHAR(255) UNIQUE NOT NULL COMMENT 'Email address',
  `phone` VARCHAR(20) COMMENT 'Phone number',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'Record creation date',
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Last update date',
  INDEX `idx_email` (`email`),
  INDEX `idx_created` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='User information table';

-- ============================================
-- CARDS TABLE
-- Stores payment card information
-- ============================================
CREATE TABLE IF NOT EXISTS `cards_table` (
  `id` INT AUTO_INCREMENT PRIMARY KEY COMMENT 'Unique card identifier',
  `user_id` INT NOT NULL COMMENT 'Reference to user',
  `card_type` VARCHAR(50) NOT NULL COMMENT 'Card type (Visa, Mastercard, Amex, etc.)',
  `last_four` VARCHAR(4) NOT NULL COMMENT 'Last 4 digits of card',
  `security_level` INT DEFAULT 3 COMMENT 'Security level (1-5 scale)',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'Record creation date',
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Last update date',
  FOREIGN KEY (`user_id`) REFERENCES `users_table`(`id`) ON DELETE CASCADE,
  INDEX `idx_user` (`user_id`),
  INDEX `idx_created` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Payment card information table';

-- ============================================
-- BANKS TABLE
-- Stores bank account information
-- ============================================
CREATE TABLE IF NOT EXISTS `banks_table` (
  `id` INT AUTO_INCREMENT PRIMARY KEY COMMENT 'Unique bank record identifier',
  `user_id` INT NOT NULL COMMENT 'Reference to user',
  `bank_name` VARCHAR(100) NOT NULL COMMENT 'Name of bank',
  `account_type` VARCHAR(50) NOT NULL COMMENT 'Account type (Checking, Savings, etc.)',
  `security_rating` INT DEFAULT 3 COMMENT 'Security rating (1-5 scale)',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'Record creation date',
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Last update date',
  FOREIGN KEY (`user_id`) REFERENCES `users_table`(`id`) ON DELETE CASCADE,
  INDEX `idx_user` (`user_id`),
  INDEX `idx_bank` (`bank_name`),
  INDEX `idx_created` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Bank account information table';

-- ============================================
-- ASSESSMENTS TABLE
-- Stores security assessment results
-- ============================================
CREATE TABLE IF NOT EXISTS `assessments_table` (
  `id` INT AUTO_INCREMENT PRIMARY KEY COMMENT 'Unique assessment identifier',
  `user_id` INT NOT NULL COMMENT 'Reference to user',
  `stage` INT NOT NULL COMMENT 'Assessment stage (1, 2, or 3)',
  `data_json` LONGTEXT COMMENT 'Assessment data in JSON format',
  `token` VARCHAR(100) UNIQUE NOT NULL COMMENT 'Unique assessment token for report',
  `recommendations` LONGTEXT COMMENT 'Security recommendations in JSON format',
  `report_status` ENUM('pending', 'completed', 'archived') DEFAULT 'pending' COMMENT 'Report status',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'Record creation date',
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Last update date',
  FOREIGN KEY (`user_id`) REFERENCES `users_table`(`id`) ON DELETE CASCADE,
  UNIQUE KEY `uk_token` (`token`),
  INDEX `idx_user` (`user_id`),
  INDEX `idx_stage` (`stage`),
  INDEX `idx_status` (`report_status`),
  INDEX `idx_created` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='Security assessment records table';

-- ============================================
-- SESSIONS TABLE (Optional - for 2FA tracking)
-- ============================================
CREATE TABLE IF NOT EXISTS `verification_sessions` (
  `id` INT AUTO_INCREMENT PRIMARY KEY COMMENT 'Unique session identifier',
  `user_id` INT NOT NULL COMMENT 'Reference to user',
  `verification_code` VARCHAR(50) NOT NULL COMMENT '2FA verification code',
  `code_attempts` INT DEFAULT 0 COMMENT 'Number of verification attempts',
  `is_verified` BOOLEAN DEFAULT FALSE COMMENT 'Whether code has been verified',
  `expires_at` TIMESTAMP COMMENT 'Code expiration time',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'Record creation date',
  FOREIGN KEY (`user_id`) REFERENCES `users_table`(`id`) ON DELETE CASCADE,
  INDEX `idx_user` (`user_id`),
  INDEX `idx_code` (`verification_code`),
  INDEX `idx_expires` (`expires_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='2FA verification session tracking';

-- ============================================
-- VIEW: User Assessment Summary
-- Provides quick assessment stats per user
-- ============================================
CREATE OR REPLACE VIEW `user_assessment_summary` AS
SELECT 
    u.id,
    u.name,
    u.email,
    COUNT(a.id) as total_assessments,
    MAX(a.created_at) as last_assessment,
    SUM(CASE WHEN a.stage = 1 THEN 1 ELSE 0 END) as stage1_count,
    SUM(CASE WHEN a.stage = 2 THEN 1 ELSE 0 END) as stage2_count,
    SUM(CASE WHEN a.stage = 3 THEN 1 ELSE 0 END) as stage3_count
FROM `users_table` u
LEFT JOIN `assessments_table` a ON u.id = a.user_id
GROUP BY u.id, u.name, u.email;

-- ============================================
-- Sample Data (Optional)
-- Uncomment to add test data
-- ============================================

-- INSERT INTO `users_table` (`name`, `email`, `phone`) VALUES
-- ('John Family', 'john@family.com', '5551234567'),
-- ('Jane Family', 'jane@family.com', '5559876543');

-- INSERT INTO `cards_table` (`user_id`, `card_type`, `last_four`, `security_level`) VALUES
-- (1, 'Visa', '4242', 4),
-- (2, 'Mastercard', '5555', 3);

-- INSERT INTO `banks_table` (`user_id`, `bank_name`, `account_type`, `security_rating`) VALUES
-- (1, 'National Bank', 'Checking', 5),
-- (1, 'National Bank', 'Savings', 4);

-- ============================================
-- END OF SCHEMA
-- ============================================
