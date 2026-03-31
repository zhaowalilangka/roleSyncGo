SET FOREIGN_KEY_CHECKS = 0;
SET NAMES utf8mb4;
START TRANSACTION;

DELETE FROM `permission_api`;
DELETE FROM `permission_menu`;
DELETE FROM `permission_menu_api`;
DELETE FROM `permission_role`;
DELETE FROM `permission_role_menu`;
