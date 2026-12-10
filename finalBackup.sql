Enter password: 
-- MySQL dump 10.13  Distrib 8.4.13, for Linux (x86_64)
--
-- Host: localhost    Database: repair_management
-- ------------------------------------------------------
-- Server version	8.4.13

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `cart_items`
--

DROP TABLE IF EXISTS `cart_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `cart_items` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `cart_id` bigint NOT NULL,
  `item_id` bigint NOT NULL,
  `quantity` int NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_cart_items_cart_item` (`cart_id`,`item_id`),
  KEY `fk_cart_items_item` (`item_id`),
  CONSTRAINT `fk_cart_items_cart` FOREIGN KEY (`cart_id`) REFERENCES `shopping_carts` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_cart_items_item` FOREIGN KEY (`item_id`) REFERENCES `items` (`id`),
  CONSTRAINT `ck_cart_items_quantity` CHECK ((`quantity` > 0))
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cart_items`
--

LOCK TABLES `cart_items` WRITE;
/*!40000 ALTER TABLE `cart_items` DISABLE KEYS */;
/*!40000 ALTER TABLE `cart_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `companies`
--

DROP TABLE IF EXISTS `companies`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `companies` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `name` varchar(180) NOT NULL,
  `email` varchar(190) DEFAULT NULL,
  `phone` varchar(40) DEFAULT NULL,
  `address` varchar(255) DEFAULT NULL,
  `currency_code` char(3) NOT NULL,
  `status` varchar(25) NOT NULL DEFAULT 'ACTIVE',
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  `whish_wallet_phone` varchar(40) DEFAULT NULL,
  `delivery_enabled` tinyint(1) NOT NULL DEFAULT '1',
  `delivery_fee` decimal(12,2) NOT NULL DEFAULT '0.00',
  PRIMARY KEY (`id`),
  CONSTRAINT `ck_companies_status` CHECK ((`status` in (_utf8mb4'ACTIVE',_utf8mb4'SUSPENDED',_utf8mb4'CLOSED')))
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `companies`
--

LOCK TABLES `companies` WRITE;
/*!40000 ALTER TABLE `companies` DISABLE KEYS */;
INSERT INTO `companies` VALUES (1,'WolfTech','support@wolfTech.com','81509348','heri nearest to florida beach','USD','ACTIVE','2026-10-27 15:08:48.157894','2026-11-10 08:25:03.117493','+96171812300',1,7.00);
/*!40000 ALTER TABLE `companies` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `company_about_profiles`
--

DROP TABLE IF EXISTS `company_about_profiles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `company_about_profiles` (
  `company_id` bigint NOT NULL,
  `headline` varchar(180) DEFAULT NULL,
  `description` varchar(3000) DEFAULT NULL,
  `store_address` varchar(255) DEFAULT NULL,
  `contact_phone` varchar(40) DEFAULT NULL,
  `contact_email` varchar(190) DEFAULT NULL,
  `maps_url` varchar(500) DEFAULT NULL,
  `instagram_url` varchar(500) DEFAULT NULL,
  `facebook_url` varchar(500) DEFAULT NULL,
  `tiktok_url` varchar(500) DEFAULT NULL,
  `whatsapp_url` varchar(500) DEFAULT NULL,
  `website_url` varchar(500) DEFAULT NULL,
  `opening_hours` varchar(500) DEFAULT NULL,
  `updated_at` datetime(6) NOT NULL,
  PRIMARY KEY (`company_id`),
  CONSTRAINT `fk_company_about_company` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `company_about_profiles`
--

LOCK TABLES `company_about_profiles` WRITE;
/*!40000 ALTER TABLE `company_about_profiles` DISABLE KEYS */;
INSERT INTO `company_about_profiles` VALUES (1,'About WolfTech',NULL,'heri nearest to florida beach','71812300','youssef.saleh8111@gmail.com','https://maps.app.goo.gl/pDC8q9dK2evqQYTu7','https://www.instagram.com/wolftech.repair/',NULL,NULL,NULL,'https://wolftech.space/','Monday-Friday 9:00-8:00','2026-11-09 00:55:54.927526');
/*!40000 ALTER TABLE `company_about_profiles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `company_members`
--

DROP TABLE IF EXISTS `company_members`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `company_members` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `company_id` bigint NOT NULL,
  `user_id` bigint NOT NULL,
  `member_role` varchar(25) NOT NULL,
  `active` tinyint(1) NOT NULL DEFAULT '1',
  `joined_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_company_members_company_user` (`company_id`,`user_id`),
  KEY `fk_company_members_user` (`user_id`),
  CONSTRAINT `fk_company_members_company` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`),
  CONSTRAINT `fk_company_members_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`),
  CONSTRAINT `ck_company_members_role` CHECK ((`member_role` in (_utf8mb4'OWNER',_utf8mb4'MANAGER',_utf8mb4'EMPLOYEE')))
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `company_members`
--

LOCK TABLES `company_members` WRITE;
/*!40000 ALTER TABLE `company_members` DISABLE KEYS */;
INSERT INTO `company_members` VALUES (1,1,1,'OWNER',1,'2026-10-27 15:08:48.175948'),(2,1,8,'MANAGER',1,'2026-11-08 23:33:34.856007'),(3,1,3,'MANAGER',1,'2026-11-08 23:38:04.602510');
/*!40000 ALTER TABLE `company_members` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `customer_orders`
--

DROP TABLE IF EXISTS `customer_orders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `customer_orders` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `company_id` bigint NOT NULL,
  `customer_id` bigint NOT NULL,
  `order_number` varchar(60) NOT NULL,
  `status` varchar(25) NOT NULL DEFAULT 'PENDING',
  `total_amount` decimal(12,2) NOT NULL DEFAULT '0.00',
  `ordered_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `completed_at` datetime(6) DEFAULT NULL,
  `customer_name_snapshot` varchar(150) DEFAULT NULL,
  `customer_email_snapshot` varchar(190) DEFAULT NULL,
  `delivery_phone` varchar(40) DEFAULT NULL,
  `delivery_street` varchar(255) DEFAULT NULL,
  `delivery_city` varchar(120) DEFAULT NULL,
  `delivery_postal_code` varchar(24) DEFAULT NULL,
  `delivery_country` varchar(100) DEFAULT NULL,
  `delivery_notes` varchar(500) DEFAULT NULL,
  `delivery_latitude` decimal(10,7) DEFAULT NULL,
  `delivery_longitude` decimal(10,7) DEFAULT NULL,
  `fulfillment_method` varchar(20) NOT NULL DEFAULT 'DELIVERY',
  `delivery_fee` decimal(12,2) NOT NULL DEFAULT '0.00',
  `items_subtotal` decimal(12,2) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_customer_orders_company_number` (`company_id`,`order_number`),
  KEY `idx_customer_orders_company_date` (`company_id`,`ordered_at`),
  KEY `idx_customer_orders_customer_date` (`customer_id`,`ordered_at`),
  KEY `idx_orders_company_completed_at` (`company_id`,`completed_at`),
  CONSTRAINT `fk_customer_orders_company` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`),
  CONSTRAINT `fk_customer_orders_customer` FOREIGN KEY (`customer_id`) REFERENCES `users` (`id`),
  CONSTRAINT `ck_customer_orders_status` CHECK ((`status` in (_utf8mb4'PENDING',_utf8mb4'CONFIRMED',_utf8mb4'COMPLETED',_utf8mb4'CANCELLED',_utf8mb4'REFUNDED'))),
  CONSTRAINT `ck_customer_orders_total` CHECK ((`total_amount` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `customer_orders`
--

LOCK TABLES `customer_orders` WRITE;
/*!40000 ALTER TABLE `customer_orders` DISABLE KEYS */;
/*!40000 ALTER TABLE `customer_orders` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `daily_http_traffic`
--

DROP TABLE IF EXISTS `daily_http_traffic`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `daily_http_traffic` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `request_day` date NOT NULL,
  `ip_address` varchar(45) NOT NULL,
  `request_count` bigint NOT NULL DEFAULT '0',
  `inbound_bytes` bigint NOT NULL DEFAULT '0',
  `outbound_bytes_known` bigint NOT NULL DEFAULT '0',
  `last_seen_at` datetime(6) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_traffic_day_ip` (`request_day`,`ip_address`),
  KEY `idx_traffic_day` (`request_day`)
) ENGINE=InnoDB AUTO_INCREMENT=228 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `daily_http_traffic`
--

LOCK TABLES `daily_http_traffic` WRITE;
/*!40000 ALTER TABLE `daily_http_traffic` DISABLE KEYS */;
INSERT INTO `daily_http_traffic` VALUES (140,'2026-12-02','145.239.161.191',8,0,378644,'2026-12-02 01:27:07.518168'),(141,'2026-12-02','34.72.176.129',8,0,378644,'2026-12-02 05:27:17.757135'),(142,'2026-12-02','205.169.39.38',3,0,0,'2026-12-02 07:44:31.946547'),(143,'2026-12-03','66.249.67.37',2,0,0,'2026-12-03 16:56:45.994658'),(144,'2026-12-03','66.249.71.133',1,0,0,'2026-12-03 16:56:46.656040'),(145,'2026-12-05','207.46.13.102',1,0,0,'2026-12-05 03:14:30.813585'),(146,'2026-12-05','52.167.144.197',1,0,0,'2026-12-05 03:14:32.384505'),(147,'2026-12-05','207.46.13.51',1,0,0,'2026-12-05 03:14:44.819242'),(148,'2026-12-05','66.249.66.73',1,0,0,'2026-12-05 16:10:21.939426'),(149,'2026-12-05','66.249.66.166',1,0,0,'2026-12-05 16:10:22.387040'),(150,'2026-12-05','66.249.66.37',1,0,0,'2026-12-05 16:10:21.458753'),(151,'2026-12-05','94.187.20.246',52,1173,757288,'2026-12-05 18:15:44.108481'),(152,'2026-12-05','157.55.39.52',1,0,0,'2026-12-05 17:42:25.966244'),(156,'2026-12-05','145.239.161.191',8,0,378644,'2026-12-05 18:26:24.519111'),(157,'2026-12-06','178.135.19.13',84,51,1514576,'2026-12-06 13:52:18.019152'),(164,'2026-12-06','178.135.18.235',341,1058,7519910,'2026-12-06 18:58:23.493541'),(189,'2026-12-07','94.187.15.39',170,1528,3304680,'2026-12-07 15:26:12.838888'),(206,'2026-12-07','66.249.66.10',1,0,0,'2026-12-07 18:26:10.183238'),(207,'2026-12-07','66.249.66.37',1,0,0,'2026-12-07 18:26:09.074359'),(208,'2026-12-07','66.249.66.96',1,0,0,'2026-12-07 18:26:09.869264'),(209,'2026-12-08','66.249.66.37',2,0,0,'2026-12-08 00:53:55.551213'),(210,'2026-12-08','66.249.66.165',1,0,0,'2026-12-08 00:53:54.687275'),(211,'2026-12-08','94.187.15.39',8,0,378644,'2026-12-08 16:09:11.074655'),(212,'2026-12-08','47.128.22.205',6,0,238972,'2026-12-08 16:16:23.863091'),(213,'2026-12-08','188.215.94.182',3,0,0,'2026-12-08 16:16:27.362844'),(214,'2026-12-08','209.87.87.245',6,0,238972,'2026-12-08 16:16:45.061248'),(215,'2026-12-08','103.188.169.154',3,0,0,'2026-12-08 16:16:27.384687'),(216,'2026-12-08','87.84.111.146',3,0,0,'2026-12-08 16:16:26.990813'),(217,'2026-12-08','203.109.63.246',1,0,0,'2026-12-08 16:16:28.560701'),(218,'2026-12-08','74.1.192.72',3,0,0,'2026-12-08 16:16:28.612834'),(219,'2026-12-08','23.109.176.94',3,0,0,'2026-12-08 16:16:34.416460'),(220,'2026-12-08','47.128.29.91',3,0,0,'2026-12-08 16:16:26.301021'),(221,'2026-12-08','152.39.130.32',1,0,0,'2026-12-08 16:16:26.854588'),(222,'2026-12-08','64.105.60.87',6,0,238972,'2026-12-08 16:16:30.403016'),(223,'2026-12-08','209.242.194.169',6,0,238972,'2026-12-08 16:16:25.649787'),(224,'2026-12-08','218.189.173.153',5,0,197278,'2026-12-08 16:16:26.239989'),(225,'2026-12-08','23.27.251.177',3,0,0,'2026-12-08 16:16:28.196822'),(226,'2026-12-08','47.128.52.103',3,0,0,'2026-12-08 16:17:49.786287'),(227,'2026-12-08','37.59.187.20',8,0,378644,'2026-12-08 17:57:12.715161');
/*!40000 ALTER TABLE `daily_http_traffic` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `expenses`
--

DROP TABLE IF EXISTS `expenses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `expenses` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `company_id` bigint DEFAULT NULL,
  `category` varchar(80) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  `amount` decimal(12,2) NOT NULL,
  `currency_code` char(3) NOT NULL,
  `expense_date` date NOT NULL,
  `created_by_user_id` bigint DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`),
  KEY `fk_expenses_creator` (`created_by_user_id`),
  KEY `idx_expenses_company_date` (`company_id`,`expense_date`),
  CONSTRAINT `fk_expenses_company` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`),
  CONSTRAINT `fk_expenses_creator` FOREIGN KEY (`created_by_user_id`) REFERENCES `users` (`id`),
  CONSTRAINT `ck_expenses_amount` CHECK ((`amount` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `expenses`
--

LOCK TABLES `expenses` WRITE;
/*!40000 ALTER TABLE `expenses` DISABLE KEYS */;
/*!40000 ALTER TABLE `expenses` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `flyway_schema_history`
--

DROP TABLE IF EXISTS `flyway_schema_history`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `flyway_schema_history` (
  `installed_rank` int NOT NULL,
  `version` varchar(50) DEFAULT NULL,
  `description` varchar(200) NOT NULL,
  `type` varchar(20) NOT NULL,
  `script` varchar(1000) NOT NULL,
  `checksum` int DEFAULT NULL,
  `installed_by` varchar(100) NOT NULL,
  `installed_on` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `execution_time` int NOT NULL,
  `success` tinyint(1) NOT NULL,
  PRIMARY KEY (`installed_rank`),
  KEY `flyway_schema_history_s_idx` (`success`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `flyway_schema_history`
--

LOCK TABLES `flyway_schema_history` WRITE;
/*!40000 ALTER TABLE `flyway_schema_history` DISABLE KEYS */;
INSERT INTO `flyway_schema_history` VALUES (1,'1','init repair management','SQL','V1__init_repair_management.sql',2010149298,'repair_app','2026-10-27 15:07:47',1229,1),(2,'2','finance integrity','SQL','V2__finance_integrity.sql',537460366,'repair_app','2026-10-27 15:07:48',486,1),(3,'3','item images','SQL','V3__item_images.sql',-871535043,'repair_app','2026-10-27 15:07:48',180,1),(4,'4','repair client contact','SQL','V4__repair_client_contact.sql',1329953006,'repair_app','2026-10-27 15:07:48',107,1),(5,'5','repair customer tracking','SQL','V5__repair_customer_tracking.sql',-160763793,'repair_app','2026-10-27 15:07:48',114,1),(6,'6','public account types','SQL','V6__public_account_types.sql',-1279569680,'repair_app','2026-10-27 15:07:49',242,1),(7,'7','order delivery location','SQL','V7__order_delivery_location.sql',1386199048,'repair_app','2026-10-27 15:07:49',152,1),(8,'8','repair reports and product categories','SQL','V8__repair_reports_and_product_categories.sql',-1090525332,'repair_app','2026-10-27 15:07:49',594,1),(9,'9','device compatibility and repair parts','SQL','V9__device_compatibility_and_repair_parts.sql',1329716163,'repair_app','2026-10-27 15:07:50',262,1),(10,'10','item store visibility','SQL','V10__item_store_visibility.sql',1640989074,'repair_app','2026-10-27 15:07:50',526,1),(11,'11','manual whish wallet transfers','SQL','V11__manual_whish_wallet_transfers.sql',288747907,'repair_app','2026-10-27 15:07:51',397,1),(12,'12','whish sender contact','SQL','V12__whish_sender_contact.sql',1572490955,'repair_app','2026-10-27 15:07:51',137,1),(13,'13','add multiple images for item.sql','SQL','V13__add_multiple_images_for_item.sql.sql',-517482116,'repair_app','2026-11-07 00:01:42',261,1),(14,'14','support chat','SQL','V14__support_chat.sql',718707786,'repair_app','2026-11-08 23:20:56',526,1),(15,'15','support presence and offline messages','SQL','V15__support_presence_and_offline_messages.sql',265528208,'repair_app','2026-11-08 23:20:56',345,1),(16,'16','company about profiles','SQL','V16__company_about_profiles.sql',-1631059773,'repair_app','2026-11-08 23:20:57',127,1),(17,'18','item percentage offers','SQL','V18__item_percentage_offers.sql',599615015,'repair_app','2026-11-08 23:20:57',99,1),(18,'19','delivery fees and daily traffic','SQL','V19__delivery_fees_and_daily_traffic.sql',1426729684,'repair_app','2026-11-09 22:14:21',1191,1),(19,'20','manual sales','SQL','V20__manual_sales.sql',-1401173953,'repair_app','2026-12-06 17:56:48',905,1);
/*!40000 ALTER TABLE `flyway_schema_history` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `invoice_lines`
--

DROP TABLE IF EXISTS `invoice_lines`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `invoice_lines` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `invoice_id` bigint NOT NULL,
  `description` varchar(255) NOT NULL,
  `quantity` decimal(10,2) NOT NULL DEFAULT '1.00',
  `unit_price` decimal(12,2) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_invoice_lines_invoice` (`invoice_id`),
  CONSTRAINT `fk_invoice_lines_invoice` FOREIGN KEY (`invoice_id`) REFERENCES `invoices` (`id`),
  CONSTRAINT `ck_invoice_lines_price` CHECK ((`unit_price` >= 0)),
  CONSTRAINT `ck_invoice_lines_quantity` CHECK ((`quantity` > 0))
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `invoice_lines`
--

LOCK TABLES `invoice_lines` WRITE;
/*!40000 ALTER TABLE `invoice_lines` DISABLE KEYS */;
INSERT INTO `invoice_lines` VALUES (1,1,'Repair labor',1.00,10.00);
/*!40000 ALTER TABLE `invoice_lines` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `invoices`
--

DROP TABLE IF EXISTS `invoices`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `invoices` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `company_id` bigint NOT NULL,
  `customer_id` bigint NOT NULL,
  `order_id` bigint DEFAULT NULL,
  `repair_id` bigint DEFAULT NULL,
  `invoice_number` varchar(60) NOT NULL,
  `status` varchar(25) NOT NULL DEFAULT 'DRAFT',
  `subtotal` decimal(12,2) NOT NULL DEFAULT '0.00',
  `tax_amount` decimal(12,2) NOT NULL DEFAULT '0.00',
  `total_amount` decimal(12,2) NOT NULL DEFAULT '0.00',
  `issued_at` datetime(6) DEFAULT NULL,
  `due_at` datetime(6) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `repair_technician_snapshot` varchar(150) DEFAULT NULL,
  `repair_diagnosis_snapshot` text,
  `repair_work_snapshot` text,
  `repair_device_snapshot` varchar(360) DEFAULT NULL,
  `repair_labor_cost_snapshot` decimal(12,2) DEFAULT NULL,
  `repair_parts_cost_snapshot` decimal(12,2) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_invoices_company_number` (`company_id`,`invoice_number`),
  UNIQUE KEY `uq_invoices_order_id` (`order_id`),
  UNIQUE KEY `uq_invoices_repair_id` (`repair_id`),
  KEY `fk_invoices_customer` (`customer_id`),
  KEY `idx_invoices_company_date` (`company_id`,`issued_at`),
  CONSTRAINT `fk_invoices_company` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`),
  CONSTRAINT `fk_invoices_customer` FOREIGN KEY (`customer_id`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_invoices_order` FOREIGN KEY (`order_id`) REFERENCES `customer_orders` (`id`),
  CONSTRAINT `fk_invoices_repair` FOREIGN KEY (`repair_id`) REFERENCES `repair_requests` (`id`),
  CONSTRAINT `ck_invoices_amounts` CHECK (((`subtotal` >= 0) and (`tax_amount` >= 0) and (`total_amount` >= 0))),
  CONSTRAINT `ck_invoices_source_exclusive` CHECK (((`order_id` is null) or (`repair_id` is null))),
  CONSTRAINT `ck_invoices_status` CHECK ((`status` in (_utf8mb4'DRAFT',_utf8mb4'ISSUED',_utf8mb4'PAID',_utf8mb4'VOID')))
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `invoices`
--

LOCK TABLES `invoices` WRITE;
/*!40000 ALTER TABLE `invoices` DISABLE KEYS */;
INSERT INTO `invoices` VALUES (1,1,3,NULL,1,'INV-3B58A52CC79B4648870C','PAID',10.00,0.00,10.00,'2026-10-30 19:25:54.035715','2026-11-13 21:59:00.000000','2026-10-30 19:25:44.859112','owner','jhjk','hjkhj','Phone Samsung S24 Ultra',5.00,0.00);
/*!40000 ALTER TABLE `invoices` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `item_compatibilities`
--

DROP TABLE IF EXISTS `item_compatibilities`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `item_compatibilities` (
  `item_id` bigint NOT NULL,
  `device_type` varchar(100) NOT NULL,
  `device_brand` varchar(100) NOT NULL,
  `device_model` varchar(120) NOT NULL,
  UNIQUE KEY `uq_item_compatibility` (`item_id`,`device_type`,`device_brand`,`device_model`),
  KEY `idx_compat_model` (`device_type`,`device_brand`,`device_model`),
  CONSTRAINT `fk_compat_item` FOREIGN KEY (`item_id`) REFERENCES `items` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `item_compatibilities`
--

LOCK TABLES `item_compatibilities` WRITE;
/*!40000 ALTER TABLE `item_compatibilities` DISABLE KEYS */;
INSERT INTO `item_compatibilities` VALUES (1,'Phone','HONOR','*'),(3,'Phone','Honor','*'),(4,'Phone','Honor','*'),(1,'Phone','INFINIX','*'),(3,'Phone','INFINIX','*'),(4,'Phone','Infinix','*'),(2,'Phone','Iphone','*'),(3,'Phone','Iphone','17 pro'),(3,'Phone','Iphone','17 pro max'),(1,'Phone','Samsung','*'),(3,'Phone','Samsung','*'),(4,'Phone','Samsung','*'),(4,'Phone','Universal','*'),(5,'Phone','Universal','*'),(6,'Phone','Universal','*'),(7,'Phone','Universal','*'),(8,'Phone','Universal','*'),(9,'Phone','Universal','*'),(1,'Phone','xiaomi','*'),(3,'Phone','Xiaomi','*');
/*!40000 ALTER TABLE `item_compatibilities` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `item_images`
--

DROP TABLE IF EXISTS `item_images`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `item_images` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `items_id` bigint NOT NULL,
  `image_filename` varchar(255) NOT NULL,
  `image_type` varchar(50) NOT NULL,
  `set_order` int DEFAULT NULL,
  `sort_order` int NOT NULL DEFAULT '1',
  `is_primary` tinyint(1) DEFAULT '1',
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`),
  KEY `items_id` (`items_id`),
  CONSTRAINT `item_images_ibfk_1` FOREIGN KEY (`items_id`) REFERENCES `items` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `item_images`
--

LOCK TABLES `item_images` WRITE;
/*!40000 ALTER TABLE `item_images` DISABLE KEYS */;
/*!40000 ALTER TABLE `item_images` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `item_offers`
--

DROP TABLE IF EXISTS `item_offers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `item_offers` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `item_id` bigint NOT NULL,
  `discount_percent` int NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_item_offers_item` (`item_id`),
  CONSTRAINT `fk_item_offers_item` FOREIGN KEY (`item_id`) REFERENCES `items` (`id`),
  CONSTRAINT `chk_item_offers_percent` CHECK ((`discount_percent` between 1 and 90))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `item_offers`
--

LOCK TABLES `item_offers` WRITE;
/*!40000 ALTER TABLE `item_offers` DISABLE KEYS */;
/*!40000 ALTER TABLE `item_offers` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `items`
--

DROP TABLE IF EXISTS `items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `items` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `company_id` bigint NOT NULL,
  `sku` varchar(90) NOT NULL,
  `name` varchar(180) NOT NULL,
  `description` text,
  `cost_price` decimal(12,2) NOT NULL DEFAULT '0.00',
  `selling_price` decimal(12,2) NOT NULL DEFAULT '0.00',
  `stock_quantity` int NOT NULL DEFAULT '0',
  `active` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  `image_filename` varchar(80) DEFAULT NULL,
  `image_content_type` varchar(32) DEFAULT NULL,
  `category` varchar(80) NOT NULL DEFAULT 'General',
  `device_type` varchar(100) NOT NULL DEFAULT 'General',
  `device_brand` varchar(100) NOT NULL DEFAULT 'Universal',
  `visible_to_clients` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_items_company_sku` (`company_id`,`sku`),
  KEY `idx_items_company_name` (`company_id`,`name`),
  KEY `idx_items_company_category` (`company_id`,`category`),
  KEY `idx_items_company_device` (`company_id`,`device_type`,`device_brand`),
  KEY `idx_items_client_catalog` (`company_id`,`active`,`visible_to_clients`),
  CONSTRAINT `fk_items_company` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`),
  CONSTRAINT `ck_items_prices` CHECK (((`cost_price` >= 0) and (`selling_price` >= 0))),
  CONSTRAINT `ck_items_stock` CHECK ((`stock_quantity` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `items`
--

LOCK TABLES `items` WRITE;
/*!40000 ALTER TABLE `items` DISABLE KEYS */;
INSERT INTO `items` VALUES (1,1,'MX-HC284','PD25w Fast Charging','A+C Dual Port Output& LED indicator Light Trend fast charger\nPD25W Fast charging\nA+C Dual Port Output',3.50,12.00,2,1,'2026-11-03 09:58:14.175277','2026-11-07 18:45:49.678253','ae716059-5de4-4c13-a0f9-4e1a666aa283.webp','image/webp','Charger','Phone','Samsung',1),(2,1,'MX-HC284I','PD25w Fast Charging','A+C Dual Port Output& LED indicator Light Trend fast charger\nPD25W Fast charging\nA+C Dual Port Output',3.50,12.00,1,1,'2026-11-03 11:59:02.632135','2026-11-07 18:46:03.471826','643cd2a8-1952-4045-beb2-f662579db4b8.webp','image/webp','Charger','Phone','Iphone',1),(3,1,'XS11','FONENG Braided Data Cable 18W','Private mold design OD4.0 braided wire body, wear-resistant 18W\nFor Type-C 1000mm\nBraided Wire\nOD4.0 thick cable body\nResistant to bending',0.85,4.00,0,1,'2026-11-03 12:08:42.626749','2026-12-07 06:29:34.505515','039c0f63-730f-4ef7-8855-9bdbcd048ff1.webp','image/webp','Cable','Phone','FONENG',1),(4,1,'MX-CB371','60W Holder data Cable','TYPE-C to TYPE-C\nPhone holder\ncable 1.2m\ncharging 60W',4.00,10.00,2,1,'2026-11-03 13:46:07.292019','2026-11-07 18:43:43.350155','b65f4723-a7c2-4b09-91e8-3d12ef0b7d34.webp','image/webp','Cable','Phone','Universal',1),(5,1,'EU73','FONENG Single-C fast Charger 45W','Support last charging protocols such as QC2.0/3.0/4+, AFC, FCP, SCP, PD2.0/3.0, and PPS\nFor Type-C to Type-C \n1000mm cable\nGallium Nitride\nPPS fast charging',6.50,18.00,2,1,'2026-11-03 13:51:56.487958','2026-12-07 06:22:33.821446','8827f90d-7850-4bb1-a479-adff167b881b.webp','image/webp','Charger','Phone','Universal',1),(6,1,'GF-1','RELIEF Screen protector','HD FLEXIBLE HYDROGEL FILM',0.50,5.00,89,1,'2026-12-05 17:49:47.016241','2026-12-06 18:34:29.832475',NULL,NULL,'Screen-Protector','Phone','Universal',0),(7,1,'SUNSHINEUV1','SCREEN protector sunshine','HD Fiber Glass Film UV-1',1.10,8.00,23,1,'2026-12-05 18:01:11.896253','2026-12-06 18:07:26.783323',NULL,NULL,'Screen-Protector','Phone','Universal',0),(8,1,'2023090837299','PHOTO PAPER SET FOR PHOTO PRINTER','Photo Paper Size: 195*100mm\nMaterials included: Photo Paper and Matte Lamination, Ribbon* 1Roll, Cutting Mat*1 Piece,Scraper *1 Piece.',1.40,10.00,27,1,'2026-12-05 18:15:43.714473','2026-12-06 18:38:57.043508',NULL,NULL,'Screen-Back-Protector-Printing','Phone','Universal',0),(9,1,'XS10','FONENG USB-A to Micro USB Cable','Private mold design OD4.0 braided wire body, wear-resistant 18W\nFor Micro USB 1000mm\nBraided Wire\nOD4.0 thick cable body\nResistant to bending',0.85,4.00,0,1,'2026-12-07 06:15:59.290372','2026-12-07 06:28:08.455899',NULL,NULL,'Cable','Phone','Universal',1);
/*!40000 ALTER TABLE `items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `manual_sales`
--

DROP TABLE IF EXISTS `manual_sales`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `manual_sales` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `company_id` bigint NOT NULL,
  `item_id` bigint NOT NULL,
  `recorded_by_user_id` bigint NOT NULL,
  `customer_name` varchar(150) NOT NULL,
  `item_name_snapshot` varchar(180) NOT NULL,
  `item_sku_snapshot` varchar(90) NOT NULL,
  `quantity` int NOT NULL,
  `unit_selling_price` decimal(12,2) NOT NULL,
  `unit_cost_price` decimal(12,2) NOT NULL,
  `currency_code` char(3) NOT NULL,
  `purchase_date` date NOT NULL,
  `recorded_at` datetime(6) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_manual_sales_item` (`item_id`),
  KEY `fk_manual_sales_actor` (`recorded_by_user_id`),
  KEY `idx_manual_sales_company_date` (`company_id`,`purchase_date`,`id`),
  CONSTRAINT `fk_manual_sales_actor` FOREIGN KEY (`recorded_by_user_id`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_manual_sales_company` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`),
  CONSTRAINT `fk_manual_sales_item` FOREIGN KEY (`item_id`) REFERENCES `items` (`id`),
  CONSTRAINT `ck_manual_sales_cost_price` CHECK ((`unit_cost_price` >= 0)),
  CONSTRAINT `ck_manual_sales_quantity` CHECK ((`quantity` > 0)),
  CONSTRAINT `ck_manual_sales_selling_price` CHECK ((`unit_selling_price` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `manual_sales`
--

LOCK TABLES `manual_sales` WRITE;
/*!40000 ALTER TABLE `manual_sales` DISABLE KEYS */;
INSERT INTO `manual_sales` VALUES (1,1,7,1,'Rabih Mostafa','SCREEN protector sunshine','SUNSHINEUV1',1,8.00,1.10,'USD','2026-12-06','2026-12-06 18:03:55.464529'),(2,1,6,1,'hassan','RELIEF Screen protector','GF-1',1,5.00,0.50,'USD','2026-12-02','2026-12-06 18:34:01.334476'),(3,1,6,1,'Ayman Daher','RELIEF Screen protector','GF-1',1,5.00,0.50,'USD','2026-12-02','2026-12-06 18:34:29.825396'),(4,1,5,1,'Roula','FONENG Single-C fast Charger 45W','EU73',1,18.00,6.50,'USD','2026-12-04','2026-12-06 18:51:33.133501'),(5,1,9,1,'Kamel','FONENG USB-A to Micro USB Cable','XS10',1,4.00,0.85,'USD','2026-12-01','2026-12-07 06:27:02.500636'),(6,1,9,1,'ayman daher','FONENG USB-A to Micro USB Cable','XS10',1,4.00,0.85,'USD','2026-12-01','2026-12-07 06:27:42.541744'),(7,1,9,1,'youssef customer1','FONENG USB-A to Micro USB Cable','XS10',1,4.00,0.85,'USD','2026-12-07','2026-12-07 06:28:08.449125'),(8,1,3,1,'youssef customer2','FONENG Braided Data Cable 18W','XS11',1,4.00,0.85,'USD','2026-12-07','2026-12-07 06:29:10.848136'),(9,1,3,1,'youssef customer3','FONENG Braided Data Cable 18W','XS11',1,4.00,0.85,'USD','2026-12-07','2026-12-07 06:29:20.085467'),(10,1,3,1,'youssef customer4','FONENG Braided Data Cable 18W','XS11',1,4.00,0.85,'USD','2026-12-07','2026-12-07 06:29:34.496729');
/*!40000 ALTER TABLE `manual_sales` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `order_items`
--

DROP TABLE IF EXISTS `order_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `order_items` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `order_id` bigint NOT NULL,
  `item_id` bigint NOT NULL,
  `item_name_snapshot` varchar(180) NOT NULL,
  `quantity` int NOT NULL,
  `unit_selling_price` decimal(12,2) NOT NULL,
  `unit_cost_price` decimal(12,2) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_order_items_order_item` (`order_id`,`item_id`),
  KEY `fk_order_items_item` (`item_id`),
  CONSTRAINT `fk_order_items_item` FOREIGN KEY (`item_id`) REFERENCES `items` (`id`),
  CONSTRAINT `fk_order_items_order` FOREIGN KEY (`order_id`) REFERENCES `customer_orders` (`id`),
  CONSTRAINT `ck_order_items_prices` CHECK (((`unit_selling_price` >= 0) and (`unit_cost_price` >= 0))),
  CONSTRAINT `ck_order_items_quantity` CHECK ((`quantity` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `order_items`
--

LOCK TABLES `order_items` WRITE;
/*!40000 ALTER TABLE `order_items` DISABLE KEYS */;
/*!40000 ALTER TABLE `order_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payments`
--

DROP TABLE IF EXISTS `payments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payments` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `invoice_id` bigint NOT NULL,
  `amount` decimal(12,2) NOT NULL,
  `payment_method` varchar(30) NOT NULL,
  `status` varchar(25) NOT NULL DEFAULT 'PENDING',
  `provider_reference` varchar(190) DEFAULT NULL,
  `paid_at` datetime(6) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_payments_invoice_reference` (`invoice_id`,`provider_reference`),
  KEY `idx_payments_invoice_status` (`invoice_id`,`status`),
  CONSTRAINT `fk_payments_invoice` FOREIGN KEY (`invoice_id`) REFERENCES `invoices` (`id`),
  CONSTRAINT `ck_payments_amount` CHECK ((`amount` > 0)),
  CONSTRAINT `ck_payments_method` CHECK ((`payment_method` in (_utf8mb4'CASH',_utf8mb4'CARD',_utf8mb4'BANK_TRANSFER',_utf8mb4'ONLINE',_utf8mb4'WHISH_TRANSFER'))),
  CONSTRAINT `ck_payments_status` CHECK ((`status` in (_utf8mb4'PENDING',_utf8mb4'COMPLETED',_utf8mb4'FAILED',_utf8mb4'REFUNDED')))
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payments`
--

LOCK TABLES `payments` WRITE;
/*!40000 ALTER TABLE `payments` DISABLE KEYS */;
INSERT INTO `payments` VALUES (1,1,10.00,'WHISH_TRANSFER','COMPLETED','BZNZNNS','2026-10-30 19:28:58.729900','2026-10-30 19:28:58.729900');
/*!40000 ALTER TABLE `payments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `platform_fees`
--

DROP TABLE IF EXISTS `platform_fees`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `platform_fees` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `company_id` bigint NOT NULL,
  `order_id` bigint DEFAULT NULL,
  `repair_id` bigint DEFAULT NULL,
  `fee_type` varchar(25) NOT NULL,
  `fee_amount` decimal(12,2) NOT NULL,
  `currency_code` char(3) NOT NULL,
  `status` varchar(25) NOT NULL DEFAULT 'PENDING',
  `earned_at` datetime(6) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_platform_fees_order_type` (`order_id`,`fee_type`),
  UNIQUE KEY `uq_platform_fees_repair_type` (`repair_id`,`fee_type`),
  KEY `idx_platform_fees_company_date` (`company_id`,`earned_at`),
  CONSTRAINT `fk_platform_fees_company` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`),
  CONSTRAINT `fk_platform_fees_order` FOREIGN KEY (`order_id`) REFERENCES `customer_orders` (`id`),
  CONSTRAINT `fk_platform_fees_repair` FOREIGN KEY (`repair_id`) REFERENCES `repair_requests` (`id`),
  CONSTRAINT `ck_platform_fees_amount` CHECK ((`fee_amount` >= 0)),
  CONSTRAINT `ck_platform_fees_status` CHECK ((`status` in (_utf8mb4'PENDING',_utf8mb4'EARNED',_utf8mb4'REFUNDED'))),
  CONSTRAINT `ck_platform_fees_type` CHECK ((`fee_type` in (_utf8mb4'COMMISSION',_utf8mb4'SUBSCRIPTION',_utf8mb4'OTHER')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `platform_fees`
--

LOCK TABLES `platform_fees` WRITE;
/*!40000 ALTER TABLE `platform_fees` DISABLE KEYS */;
/*!40000 ALTER TABLE `platform_fees` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `repair_parts`
--

DROP TABLE IF EXISTS `repair_parts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `repair_parts` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `repair_id` bigint NOT NULL,
  `item_id` bigint NOT NULL,
  `quantity` int NOT NULL,
  `unit_selling_price` decimal(12,2) NOT NULL,
  `unit_cost_price` decimal(12,2) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_repair_parts_repair` (`repair_id`),
  KEY `fk_repair_parts_item` (`item_id`),
  CONSTRAINT `fk_repair_parts_item` FOREIGN KEY (`item_id`) REFERENCES `items` (`id`),
  CONSTRAINT `fk_repair_parts_repair` FOREIGN KEY (`repair_id`) REFERENCES `repair_requests` (`id`),
  CONSTRAINT `ck_repair_parts_prices` CHECK (((`unit_selling_price` >= 0) and (`unit_cost_price` >= 0))),
  CONSTRAINT `ck_repair_parts_quantity` CHECK ((`quantity` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `repair_parts`
--

LOCK TABLES `repair_parts` WRITE;
/*!40000 ALTER TABLE `repair_parts` DISABLE KEYS */;
/*!40000 ALTER TABLE `repair_parts` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `repair_requests`
--

DROP TABLE IF EXISTS `repair_requests`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `repair_requests` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `company_id` bigint NOT NULL,
  `customer_id` bigint NOT NULL,
  `assigned_employee_id` bigint DEFAULT NULL,
  `device_type` varchar(100) NOT NULL,
  `brand` varchar(100) DEFAULT NULL,
  `model` varchar(120) DEFAULT NULL,
  `issue_description` text NOT NULL,
  `status` varchar(30) NOT NULL DEFAULT 'NEW',
  `labor_charge` decimal(12,2) NOT NULL DEFAULT '0.00',
  `labor_cost` decimal(12,2) NOT NULL DEFAULT '0.00',
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `completed_at` datetime(6) DEFAULT NULL,
  `client_name` varchar(150) DEFAULT NULL,
  `client_phone` varchar(40) DEFAULT NULL,
  `diagnosis` text,
  `work_performed` text,
  PRIMARY KEY (`id`),
  KEY `fk_repair_requests_employee` (`assigned_employee_id`),
  KEY `idx_repair_requests_company_status` (`company_id`,`status`),
  KEY `idx_repair_requests_customer_date` (`customer_id`,`created_at`),
  KEY `idx_repairs_company_completed_at` (`company_id`,`completed_at`),
  CONSTRAINT `fk_repair_requests_company` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`),
  CONSTRAINT `fk_repair_requests_customer` FOREIGN KEY (`customer_id`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_repair_requests_employee` FOREIGN KEY (`assigned_employee_id`) REFERENCES `users` (`id`),
  CONSTRAINT `ck_repair_requests_costs` CHECK (((`labor_charge` >= 0) and (`labor_cost` >= 0))),
  CONSTRAINT `ck_repair_requests_status` CHECK ((`status` in (_utf8mb4'NEW',_utf8mb4'DIAGNOSING',_utf8mb4'WAITING_PARTS',_utf8mb4'IN_PROGRESS',_utf8mb4'COMPLETED',_utf8mb4'DELIVERED',_utf8mb4'CANCELLED')))
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `repair_requests`
--

LOCK TABLES `repair_requests` WRITE;
/*!40000 ALTER TABLE `repair_requests` DISABLE KEYS */;
INSERT INTO `repair_requests` VALUES (1,1,3,1,'Phone','Samsung','S24 Ultra','the Mobile doesn\'t run up with annoying noise','DELIVERED',10.00,5.00,'2026-10-30 19:15:00.212914','2026-10-30 19:25:19.395889','saer','81509348','jhjk','hjkhj');
/*!40000 ALTER TABLE `repair_requests` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `repair_updates`
--

DROP TABLE IF EXISTS `repair_updates`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `repair_updates` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `repair_id` bigint NOT NULL,
  `updated_by_user_id` bigint NOT NULL,
  `new_status` varchar(30) NOT NULL,
  `note` text,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `customer_note` varchar(2000) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_repair_updates_user` (`updated_by_user_id`),
  KEY `idx_repair_updates_repair_date` (`repair_id`,`created_at`),
  CONSTRAINT `fk_repair_updates_repair` FOREIGN KEY (`repair_id`) REFERENCES `repair_requests` (`id`),
  CONSTRAINT `fk_repair_updates_user` FOREIGN KEY (`updated_by_user_id`) REFERENCES `users` (`id`),
  CONSTRAINT `ck_repair_updates_status` CHECK ((`new_status` in (_utf8mb4'NEW',_utf8mb4'DIAGNOSING',_utf8mb4'WAITING_PARTS',_utf8mb4'IN_PROGRESS',_utf8mb4'COMPLETED',_utf8mb4'DELIVERED',_utf8mb4'CANCELLED')))
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `repair_updates`
--

LOCK TABLES `repair_updates` WRITE;
/*!40000 ALTER TABLE `repair_updates` DISABLE KEYS */;
INSERT INTO `repair_updates` VALUES (1,1,3,'NEW','Repair request received','2026-10-30 19:15:00.244323',NULL),(2,1,1,'NEW','Assigned to staff member #1','2026-10-30 19:17:37.059970',NULL),(3,1,1,'DIAGNOSING','test1','2026-10-30 19:18:45.792348','test2'),(4,1,1,'DIAGNOSING','Repair charges updated','2026-10-30 19:23:24.526578',NULL),(5,1,1,'IN_PROGRESS','','2026-10-30 19:24:37.325005',''),(6,1,1,'IN_PROGRESS','Repair report updated; customer invoice will contain diagnosis and work performed','2026-10-30 19:25:18.991878',NULL),(7,1,1,'COMPLETED','','2026-10-30 19:25:19.396326',''),(8,1,1,'DELIVERED','','2026-10-30 19:27:09.287375','');
/*!40000 ALTER TABLE `repair_updates` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `shopping_carts`
--

DROP TABLE IF EXISTS `shopping_carts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `shopping_carts` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `company_id` bigint NOT NULL,
  `customer_id` bigint NOT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_shopping_carts_company_customer` (`company_id`,`customer_id`),
  KEY `fk_shopping_carts_customer` (`customer_id`),
  CONSTRAINT `fk_shopping_carts_company` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`),
  CONSTRAINT `fk_shopping_carts_customer` FOREIGN KEY (`customer_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `shopping_carts`
--

LOCK TABLES `shopping_carts` WRITE;
/*!40000 ALTER TABLE `shopping_carts` DISABLE KEYS */;
INSERT INTO `shopping_carts` VALUES (1,1,2,'2026-10-27 15:23:13.797549','2026-10-27 15:23:13.797549'),(2,1,3,'2026-10-30 19:12:35.350900','2026-10-30 19:12:35.350900'),(3,1,4,'2026-10-30 19:56:50.076663','2026-10-30 19:56:50.076663'),(4,1,5,'2026-11-03 17:02:02.292317','2026-11-03 17:02:02.292317'),(5,1,7,'2026-11-08 21:49:21.863326','2026-11-08 21:49:21.863326'),(6,1,8,'2026-11-08 22:25:09.340451','2026-11-08 22:25:09.340451'),(7,1,9,'2026-11-09 06:31:54.941260','2026-11-09 06:31:54.941260');
/*!40000 ALTER TABLE `shopping_carts` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `stock_movements`
--

DROP TABLE IF EXISTS `stock_movements`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `stock_movements` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `item_id` bigint NOT NULL,
  `performed_by_user_id` bigint DEFAULT NULL,
  `movement_type` varchar(25) NOT NULL,
  `quantity_change` int NOT NULL,
  `note` varchar(255) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`),
  KEY `fk_stock_movements_user` (`performed_by_user_id`),
  KEY `idx_stock_movements_item_date` (`item_id`,`created_at`),
  CONSTRAINT `fk_stock_movements_item` FOREIGN KEY (`item_id`) REFERENCES `items` (`id`),
  CONSTRAINT `fk_stock_movements_user` FOREIGN KEY (`performed_by_user_id`) REFERENCES `users` (`id`),
  CONSTRAINT `ck_stock_movements_quantity` CHECK ((`quantity_change` <> 0)),
  CONSTRAINT `ck_stock_movements_type` CHECK ((`movement_type` in (_utf8mb4'RESTOCK',_utf8mb4'SALE',_utf8mb4'REPAIR',_utf8mb4'RETURN',_utf8mb4'ADJUSTMENT')))
) ENGINE=InnoDB AUTO_INCREMENT=24 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `stock_movements`
--

LOCK TABLES `stock_movements` WRITE;
/*!40000 ALTER TABLE `stock_movements` DISABLE KEYS */;
INSERT INTO `stock_movements` VALUES (1,1,1,'RESTOCK',2,'Opening inventory','2026-11-03 09:58:14.949651'),(2,2,1,'RESTOCK',1,'Opening inventory','2026-11-03 11:59:02.787984'),(3,3,1,'RESTOCK',2,'Opening inventory','2026-11-03 12:08:42.665337'),(4,5,1,'RESTOCK',1,'Opening inventory','2026-11-03 13:51:56.507523'),(5,4,1,'RESTOCK',2,'Restock through inventory screen','2026-11-03 13:59:51.042463'),(6,5,1,'RESTOCK',2,'Restock through inventory screen','2026-11-07 09:43:13.553306'),(7,6,1,'RESTOCK',89,'Opening inventory','2026-12-05 17:49:47.574408'),(8,7,1,'RESTOCK',24,'Opening inventory','2026-12-05 18:01:11.926146'),(9,8,1,'RESTOCK',35,'Opening inventory','2026-12-05 18:15:43.744688'),(10,7,1,'SALE',-1,'Manual sale #1','2026-12-06 18:03:55.736540'),(11,6,1,'RESTOCK',2,'I\'ve forgotten to add in the opening stock','2026-12-06 18:25:49.104787'),(12,6,1,'SALE',-1,'Manual sale #2','2026-12-06 18:34:01.381367'),(13,6,1,'SALE',-1,'Manual sale #3','2026-12-06 18:34:29.838035'),(14,5,1,'SALE',-1,'Manual sale #4','2026-12-06 18:51:33.172099'),(15,9,1,'RESTOCK',3,'Opening inventory','2026-12-07 06:15:59.591110'),(16,5,1,'RESTOCK',1,'Restock through inventory screen','2026-12-07 06:16:08.231336'),(17,3,1,'RESTOCK',1,'Restock through inventory screen','2026-12-07 06:16:24.949078'),(18,9,1,'SALE',-1,'Manual sale #5','2026-12-07 06:27:02.542809'),(19,9,1,'SALE',-1,'Manual sale #6','2026-12-07 06:27:42.580322'),(20,9,1,'SALE',-1,'Manual sale #7','2026-12-07 06:28:08.466443'),(21,3,1,'SALE',-1,'Manual sale #8','2026-12-07 06:29:10.866299'),(22,3,1,'SALE',-1,'Manual sale #9','2026-12-07 06:29:20.105368'),(23,3,1,'SALE',-1,'Manual sale #10','2026-12-07 06:29:34.513428');
/*!40000 ALTER TABLE `stock_movements` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `support_agent_presence`
--

DROP TABLE IF EXISTS `support_agent_presence`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `support_agent_presence` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `company_id` bigint NOT NULL,
  `user_id` bigint NOT NULL,
  `session_id` varchar(64) NOT NULL,
  `expires_at` datetime(6) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_support_agent_session` (`company_id`,`user_id`,`session_id`),
  KEY `fk_support_presence_user` (`user_id`),
  KEY `idx_support_presence_company_expiry` (`company_id`,`expires_at`),
  CONSTRAINT `fk_support_presence_company` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`),
  CONSTRAINT `fk_support_presence_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `support_agent_presence`
--

LOCK TABLES `support_agent_presence` WRITE;
/*!40000 ALTER TABLE `support_agent_presence` DISABLE KEYS */;
/*!40000 ALTER TABLE `support_agent_presence` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `support_conversations`
--

DROP TABLE IF EXISTS `support_conversations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `support_conversations` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `company_id` bigint NOT NULL,
  `customer_id` bigint NOT NULL,
  `status` varchar(16) NOT NULL DEFAULT 'OPEN',
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_support_company_customer` (`company_id`,`customer_id`),
  KEY `fk_support_conversations_customer` (`customer_id`),
  KEY `idx_support_company_updated` (`company_id`,`updated_at`),
  CONSTRAINT `fk_support_conversations_company` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`),
  CONSTRAINT `fk_support_conversations_customer` FOREIGN KEY (`customer_id`) REFERENCES `users` (`id`),
  CONSTRAINT `ck_support_conversation_status` CHECK ((`status` in (_utf8mb4'OPEN',_utf8mb4'CLOSED')))
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `support_conversations`
--

LOCK TABLES `support_conversations` WRITE;
/*!40000 ALTER TABLE `support_conversations` DISABLE KEYS */;
INSERT INTO `support_conversations` VALUES (1,1,7,'OPEN','2026-11-09 22:22:26.309437','2026-11-09 22:22:46.661004');
/*!40000 ALTER TABLE `support_conversations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `support_messages`
--

DROP TABLE IF EXISTS `support_messages`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `support_messages` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `conversation_id` bigint NOT NULL,
  `sender_id` bigint NOT NULL,
  `body` varchar(2000) NOT NULL,
  `created_at` datetime(6) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_support_messages_sender` (`sender_id`),
  KEY `idx_support_messages_conversation_id` (`conversation_id`,`id`),
  CONSTRAINT `fk_support_messages_conversation` FOREIGN KEY (`conversation_id`) REFERENCES `support_conversations` (`id`),
  CONSTRAINT `fk_support_messages_sender` FOREIGN KEY (`sender_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `support_messages`
--

LOCK TABLES `support_messages` WRITE;
/*!40000 ALTER TABLE `support_messages` DISABLE KEYS */;
INSERT INTO `support_messages` VALUES (1,1,7,'test help','2026-11-09 22:22:33.856296'),(2,1,1,'It\'s received','2026-11-09 22:22:46.662421');
/*!40000 ALTER TABLE `support_messages` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `support_offline_messages`
--

DROP TABLE IF EXISTS `support_offline_messages`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `support_offline_messages` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `company_id` bigint NOT NULL,
  `customer_id` bigint NOT NULL,
  `body` varchar(2000) NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `version` bigint NOT NULL DEFAULT '0',
  `reply` varchar(2000) DEFAULT NULL,
  `replied_by` bigint DEFAULT NULL,
  `replied_at` datetime(6) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_support_offline_customer` (`customer_id`),
  KEY `fk_support_offline_staff` (`replied_by`),
  KEY `idx_support_offline_company_created` (`company_id`,`created_at`),
  KEY `idx_support_offline_customer_created` (`company_id`,`customer_id`,`created_at`),
  CONSTRAINT `fk_support_offline_company` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`),
  CONSTRAINT `fk_support_offline_customer` FOREIGN KEY (`customer_id`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_support_offline_staff` FOREIGN KEY (`replied_by`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `support_offline_messages`
--

LOCK TABLES `support_offline_messages` WRITE;
/*!40000 ALTER TABLE `support_offline_messages` DISABLE KEYS */;
/*!40000 ALTER TABLE `support_offline_messages` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `full_name` varchar(150) NOT NULL,
  `email` varchar(190) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `phone` varchar(40) DEFAULT NULL,
  `platform_role` varchar(30) NOT NULL DEFAULT 'USER',
  `active` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_users_email` (`email`),
  CONSTRAINT `ck_users_platform_role` CHECK ((`platform_role` in (_utf8mb4'USER',_utf8mb4'OWNER',_utf8mb4'CLIENT',_utf8mb4'SUPER_ADMIN')))
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES (1,'owner','owner@example.com','$2a$10$0TLUSzqtuboNXwngaN1HxeauLzVSlwjejaWOjiRlofLXpmg2w93/C','81509348','SUPER_ADMIN',1,'2026-10-27 15:08:15.449990','2026-11-08 23:30:40.435039'),(2,'Saer Saleh','saersaleh71@gmail.com','$2a$10$zY9WgXIVYldQm9Cw1/XvZuGHpzwA20yN3XjcjbUJeTuBbX5Ag8EwC','','CLIENT',1,'2026-10-27 15:22:56.872645','2026-10-27 15:22:56.872645'),(3,'saer','saer@gmail.com','$2a$10$3oF7XvdBqVSC/uRvK5ugEOLKQ90KqCdesV0JC9cTA14GLEq/JKk4m','81509348','CLIENT',1,'2026-10-30 19:12:21.537854','2026-10-30 19:12:21.537854'),(4,'Mayssa','mayssa.soufi.1@gmail.com','$2a$10$GcE5.09hWiD/XHTQAjii7.v6aj.lbeqaGbR.wb9UmROWSPCoSW2n2','70425573','CLIENT',1,'2026-10-30 19:56:09.520538','2026-10-30 19:56:09.520538'),(5,'Rami tleiss','ramitleiss23@gmail.com','$2a$10$KAF.sIlDAUEfDAWiO7GU7.C5pRNNgD6ncD4QAGh3S/Rt1NGBBXMfe','71582892','CLIENT',1,'2026-11-03 17:01:49.825822','2026-11-03 17:01:49.825822'),(6,'Jihad saliba','jihadsaliba67@gmail.com','$2a$10$HL6sc31LNSzDIkDkTKKsw.IPy0oGXUqIHMkIZRRFt2dwA5ADkwpg6','71951639','CLIENT',1,'2026-11-04 15:01:44.175313','2026-11-04 15:01:44.175313'),(7,'test2saer','dfasfasd@gmail.com','$2a$10$H6r2qVd828slzpkKUWWOCOyeyh.V.Pq1spEc58UaWJHZZlkLAfR1a','','CLIENT',1,'2026-11-08 21:49:06.619149','2026-11-08 21:49:06.619149'),(8,'youssef saleh','youssef.saleh8111@gmail.com','$2a$10$Y7zL12L34QzqbMt4USfqFOfc4EUypwo27eI4J0DkPT75pSkTDZGxe','','CLIENT',1,'2026-11-08 22:24:31.099965','2026-11-08 22:24:31.099965'),(9,'youssef saleh','youssef.saleh8130@gmail.com','$2a$10$EQsj4x5E1XBIpxFvk0UyZ.A7CjW3QxFNFUliuVJG1oMkVQSYw4AKW','','CLIENT',1,'2026-11-09 06:31:30.749136','2026-11-09 06:31:30.749136');
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `whish_transfers`
--

DROP TABLE IF EXISTS `whish_transfers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `whish_transfers` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `company_id` bigint NOT NULL,
  `customer_id` bigint NOT NULL,
  `order_id` bigint DEFAULT NULL,
  `invoice_id` bigint DEFAULT NULL,
  `transfer_reference` varchar(120) NOT NULL,
  `amount` decimal(12,2) NOT NULL,
  `currency_code` char(3) NOT NULL,
  `receiver_phone_snapshot` varchar(40) NOT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'PENDING',
  `submitted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `reviewed_at` datetime(6) DEFAULT NULL,
  `reviewed_by_user_id` bigint DEFAULT NULL,
  `review_note` varchar(500) DEFAULT NULL,
  `reconciled_payment_id` bigint DEFAULT NULL,
  `sender_name` varchar(150) DEFAULT NULL,
  `sender_phone` varchar(40) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_whish_company_ref` (`company_id`,`transfer_reference`),
  UNIQUE KEY `uq_whish_reconciled_payment` (`reconciled_payment_id`),
  KEY `fk_whish_customer` (`customer_id`),
  KEY `fk_whish_reviewer` (`reviewed_by_user_id`),
  KEY `idx_whish_company_status` (`company_id`,`status`,`submitted_at`),
  KEY `idx_whish_order` (`order_id`),
  KEY `idx_whish_invoice` (`invoice_id`),
  CONSTRAINT `fk_whish_company` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`),
  CONSTRAINT `fk_whish_customer` FOREIGN KEY (`customer_id`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_whish_invoice` FOREIGN KEY (`invoice_id`) REFERENCES `invoices` (`id`),
  CONSTRAINT `fk_whish_order` FOREIGN KEY (`order_id`) REFERENCES `customer_orders` (`id`),
  CONSTRAINT `fk_whish_payment` FOREIGN KEY (`reconciled_payment_id`) REFERENCES `payments` (`id`),
  CONSTRAINT `fk_whish_reviewer` FOREIGN KEY (`reviewed_by_user_id`) REFERENCES `users` (`id`),
  CONSTRAINT `ck_whish_amount` CHECK ((`amount` > 0)),
  CONSTRAINT `ck_whish_one_source` CHECK (((`order_id` is null) <> (`invoice_id` is null))),
  CONSTRAINT `ck_whish_status` CHECK ((`status` in (_utf8mb4'PENDING',_utf8mb4'VERIFIED',_utf8mb4'REJECTED')))
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `whish_transfers`
--

LOCK TABLES `whish_transfers` WRITE;
/*!40000 ALTER TABLE `whish_transfers` DISABLE KEYS */;
INSERT INTO `whish_transfers` VALUES (1,1,3,NULL,1,'BZNZNNS',10.00,'USD','+96171812300','VERIFIED','2026-10-30 19:28:41.903326','2026-10-30 19:28:58.711778',1,NULL,1,'saer','81509348');
/*!40000 ALTER TABLE `whish_transfers` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-08 20:09:20
