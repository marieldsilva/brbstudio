-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Nov 30, 2026 at 09:06 AM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.0.30

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `brbstudiodb`
--

-- --------------------------------------------------------

--
-- Table structure for table `admin`
--

CREATE TABLE `admin` (
  `admin_id` int(11) NOT NULL,
  `f_name` varchar(50) NOT NULL,
  `l_name` varchar(50) NOT NULL,
  `email` varchar(100) NOT NULL,
  `password` varchar(255) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `admin`
--

INSERT INTO `admin` (`admin_id`, `f_name`, `l_name`, `email`, `password`, `created_at`) VALUES
(1, 'BRB', 'Administrator', 'admin@brbstudios.com', '$2a$10$AUx/P3iNjqr2lyDOShyhke9XKNkpSJaSPVl4xaiiqal28Krsw4Gwq', '2026-11-23 19:37:31');

-- --------------------------------------------------------

--
-- Table structure for table `blocked_date`
--

CREATE TABLE `blocked_date` (
  `blocked_id` int(11) NOT NULL,
  `blocked_on` date NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `blocked_time`
--

CREATE TABLE `blocked_time` (
  `blocked_time_id` int(11) NOT NULL,
  `event_date` date NOT NULL,
  `start_time` time NOT NULL,
  `end_time` time NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `booking`
--

CREATE TABLE `booking` (
  `booking_id` int(11) NOT NULL,
  `customer_id` int(11) NOT NULL,
  `event_date` date NOT NULL,
  `start_time` time NOT NULL,
  `end_time` time NOT NULL,
  `event_address` varchar(255) DEFAULT NULL,
  `voucher_code` varchar(30) DEFAULT NULL,
  `voucher_consumed` tinyint(1) NOT NULL DEFAULT 0,
  `subtotal` decimal(10,2) NOT NULL,
  `discount_amount` decimal(10,2) NOT NULL DEFAULT 0.00,
  `total_amount` decimal(10,2) NOT NULL,
  `amount_paid` decimal(10,2) NOT NULL DEFAULT 0.00,
  `status` enum('Pending','To Pay','Confirmed','Completed','Rejected','Cancelled') NOT NULL DEFAULT 'Pending',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `booking_date_lock`
--

CREATE TABLE `booking_date_lock` (
  `event_date` date NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `booking_service`
--

CREATE TABLE `booking_service` (
  `booking_id` int(11) NOT NULL,
  `service_id` int(11) NOT NULL,
  `price` decimal(10,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `customer`
--

CREATE TABLE `customer` (
  `customer_id` int(11) NOT NULL,
  `f_name` text NOT NULL,
  `l_name` text NOT NULL,
  `email` text NOT NULL,
  `contact_num` varchar(15) DEFAULT NULL,
  `password` text NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `payment`
--

CREATE TABLE `payment` (
  `payment_id` int(11) NOT NULL,
  `booking_id` int(11) NOT NULL,
  `payment_type` enum('Downpayment','Balance') NOT NULL,
  `amount` decimal(10,2) NOT NULL,
  `method` enum('GCash','Cash') NOT NULL,
  `reference_number` varchar(50) DEFAULT NULL,
  `proof_path` varchar(255) DEFAULT NULL,
  `status` enum('Pending','Verified','Rejected') NOT NULL DEFAULT 'Pending',
  `reject_reason` varchar(255) DEFAULT NULL,
  `note` varchar(255) DEFAULT NULL,
  `recorded_by` enum('Customer','Admin') NOT NULL DEFAULT 'Customer',
  `submitted_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `reviewed_at` timestamp NULL DEFAULT NULL,
  `receipt_sent_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `reschedule_request`
--

CREATE TABLE `reschedule_request` (
  `request_id` int(11) NOT NULL,
  `booking_id` int(11) NOT NULL,
  `old_date` date NOT NULL,
  `old_start_time` time NOT NULL,
  `old_end_time` time NOT NULL,
  `new_date` date NOT NULL,
  `new_start_time` time NOT NULL,
  `new_end_time` time NOT NULL,
  `status` enum('Pending','Approved','Rejected') NOT NULL DEFAULT 'Pending',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `reviewed_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `service`
--

CREATE TABLE `service` (
  `service_id` int(11) NOT NULL,
  `service_name` varchar(100) NOT NULL,
  `description` varchar(500) NOT NULL,
  `price` decimal(10,2) NOT NULL,
  `duration_hours` int(11) DEFAULT 2,
  `image_path` varchar(255) DEFAULT NULL,
  `availability` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `service`
--

INSERT INTO `service` (`service_id`, `service_name`, `description`, `price`, `duration_hours`, `image_path`, `availability`, `created_at`, `updated_at`) VALUES
(8, 'Hair and Makeup', 'Polished hair and makeup for your moment in the spotlight', 2000.00, 2, NULL, 1, '2026-11-25 01:07:15', '2026-11-29 10:00:57'),
(9, 'Modeling Workshop', 'Hands-on posing, walking and confidence sessions for new talent.', 1500.00, NULL, NULL, 1, '2026-11-25 01:07:15', '2026-11-25 01:07:15'),
(10, 'Photography', 'Portrait, event and editorial sessions with professional retouching.', 1500.00, 2, NULL, 1, '2026-11-25 01:07:15', '2026-11-25 01:07:15'),
(11, 'Event Planning', 'Thoughtful planning for an occasion that feels entirely yours', 1500.00, 2, NULL, 1, '2026-11-25 01:07:15', '2026-11-25 01:07:15'),
(12, 'Event Coordination', 'Every detail in place. Every moment beautifully on time', 1500.00, 2, NULL, 1, '2026-11-25 01:07:15', '2026-11-25 01:07:15'),
(13, 'Pageant Training and Styling', 'Runway, Q&A coaching and complete styling for the big stage.', 1500.00, 2, NULL, 1, '2026-11-25 01:07:15', '2026-11-25 01:07:15');

-- --------------------------------------------------------

--
-- Table structure for table `voucher`
--

CREATE TABLE `voucher` (
  `voucher_id` int(11) NOT NULL,
  `voucher_code` varchar(30) NOT NULL,
  `voucher_name` varchar(100) NOT NULL,
  `discount_type` enum('Percentage','Fixed') NOT NULL,
  `discount_value` decimal(10,2) NOT NULL,
  `start_date` date NOT NULL,
  `end_date` date NOT NULL,
  `usage_limit` int(11) NOT NULL,
  `used_count` int(11) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `voucher`
--

INSERT INTO `voucher` (`voucher_id`, `voucher_code`, `voucher_name`, `discount_type`, `discount_value`, `start_date`, `end_date`, `usage_limit`, `used_count`, `created_at`, `updated_at`) VALUES
(1, 'BRB10', 'Loyalty Reward', 'Percentage', 20.00, '2026-01-01', '2026-12-31', 10, 0, '2026-11-23 19:30:25', '2026-11-30 08:00:19'),
(2, 'BRBCTMS01', 'Christmas Voucher', 'Percentage', 50.00, '2026-12-01', '2026-12-31', 10, 0, '2026-11-23 19:30:25', '2026-11-23 19:30:25'),
(3, 'BRBHD10', 'Holiday Vouchers', 'Fixed', 20.00, '2026-11-01', '2026-12-31', 10, 0, '2026-11-23 19:30:25', '2026-11-23 19:30:25'),
(4, 'BRB08', 'Loyalty Reward', 'Percentage', 20.00, '2026-01-01', '2026-12-31', 10, 0, '2026-11-23 19:30:25', '2026-11-23 19:30:25'),
(5, 'BRB05', 'Loyalty Reward', 'Percentage', 20.00, '2026-01-01', '2026-12-31', 10, 0, '2026-11-23 19:30:25', '2026-11-30 08:02:13'),
(6, 'BRB02', 'Loyalty Reward', 'Percentage', 20.00, '2026-01-01', '2026-03-31', 10, 0, '2026-11-23 19:30:25', '2026-11-23 19:30:25');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `admin`
--
ALTER TABLE `admin`
  ADD PRIMARY KEY (`admin_id`),
  ADD UNIQUE KEY `uq_admin_email` (`email`);

--
-- Indexes for table `blocked_date`
--
ALTER TABLE `blocked_date`
  ADD PRIMARY KEY (`blocked_id`),
  ADD UNIQUE KEY `uq_blocked_on` (`blocked_on`);

--
-- Indexes for table `blocked_time`
--
ALTER TABLE `blocked_time`
  ADD PRIMARY KEY (`blocked_time_id`),
  ADD UNIQUE KEY `uq_blocked_time_start` (`event_date`,`start_time`),
  ADD KEY `idx_blocked_time_date` (`event_date`);

--
-- Indexes for table `booking`
--
ALTER TABLE `booking`
  ADD PRIMARY KEY (`booking_id`),
  ADD KEY `idx_booking_event_date` (`event_date`,`status`),
  ADD KEY `idx_booking_customer` (`customer_id`);

--
-- Indexes for table `booking_date_lock`
--
ALTER TABLE `booking_date_lock`
  ADD PRIMARY KEY (`event_date`);

--
-- Indexes for table `booking_service`
--
ALTER TABLE `booking_service`
  ADD PRIMARY KEY (`booking_id`,`service_id`),
  ADD KEY `idx_booking_service_service` (`service_id`);

--
-- Indexes for table `customer`
--
ALTER TABLE `customer`
  ADD PRIMARY KEY (`customer_id`);

--
-- Indexes for table `payment`
--
ALTER TABLE `payment`
  ADD PRIMARY KEY (`payment_id`),
  ADD KEY `idx_payment_booking` (`booking_id`),
  ADD KEY `idx_payment_status` (`status`,`submitted_at`);

--
-- Indexes for table `reschedule_request`
--
ALTER TABLE `reschedule_request`
  ADD PRIMARY KEY (`request_id`),
  ADD KEY `idx_reschedule_booking` (`booking_id`),
  ADD KEY `idx_reschedule_status` (`status`,`created_at`);

--
-- Indexes for table `service`
--
ALTER TABLE `service`
  ADD PRIMARY KEY (`service_id`),
  ADD UNIQUE KEY `uq_service_name` (`service_name`);

--
-- Indexes for table `voucher`
--
ALTER TABLE `voucher`
  ADD PRIMARY KEY (`voucher_id`),
  ADD UNIQUE KEY `uq_voucher_code` (`voucher_code`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `admin`
--
ALTER TABLE `admin`
  MODIFY `admin_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `blocked_date`
--
ALTER TABLE `blocked_date`
  MODIFY `blocked_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=17;

--
-- AUTO_INCREMENT for table `blocked_time`
--
ALTER TABLE `blocked_time`
  MODIFY `blocked_time_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `booking`
--
ALTER TABLE `booking`
  MODIFY `booking_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=56;

--
-- AUTO_INCREMENT for table `customer`
--
ALTER TABLE `customer`
  MODIFY `customer_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `payment`
--
ALTER TABLE `payment`
  MODIFY `payment_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=56;

--
-- AUTO_INCREMENT for table `reschedule_request`
--
ALTER TABLE `reschedule_request`
  MODIFY `request_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `service`
--
ALTER TABLE `service`
  MODIFY `service_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=17;

--
-- AUTO_INCREMENT for table `voucher`
--
ALTER TABLE `voucher`
  MODIFY `voucher_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `booking`
--
ALTER TABLE `booking`
  ADD CONSTRAINT `fk_booking_customer` FOREIGN KEY (`customer_id`) REFERENCES `customer` (`customer_id`);

--
-- Constraints for table `booking_service`
--
ALTER TABLE `booking_service`
  ADD CONSTRAINT `fk_booking_service_booking` FOREIGN KEY (`booking_id`) REFERENCES `booking` (`booking_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_booking_service_service` FOREIGN KEY (`service_id`) REFERENCES `service` (`service_id`);

--
-- Constraints for table `payment`
--
ALTER TABLE `payment`
  ADD CONSTRAINT `fk_payment_booking` FOREIGN KEY (`booking_id`) REFERENCES `booking` (`booking_id`) ON DELETE CASCADE;

--
-- Constraints for table `reschedule_request`
--
ALTER TABLE `reschedule_request`
  ADD CONSTRAINT `fk_reschedule_booking` FOREIGN KEY (`booking_id`) REFERENCES `booking` (`booking_id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
