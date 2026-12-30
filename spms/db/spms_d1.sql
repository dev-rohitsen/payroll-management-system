PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS `admin_list` (
  `admin_id` INTEGER PRIMARY KEY AUTOINCREMENT,
  `fullname` TEXT NOT NULL,
  `username` TEXT NOT NULL,
  `password` TEXT NOT NULL,
  `type` INTEGER NOT NULL DEFAULT 1,
  `status` INTEGER NOT NULL DEFAULT 1,
  `date_created` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

INSERT OR IGNORE INTO `admin_list` (`admin_id`, `fullname`, `username`, `password`, `type`, `status`, `date_created`) VALUES
(1, 'Administrator', 'admin', '0192023a7bbd73250516f069df18b500', 1, 1, '2022-02-10 07:21:51');

CREATE TABLE IF NOT EXISTS `department_list` (
  `department_id` INTEGER PRIMARY KEY AUTOINCREMENT,
  `name` TEXT NOT NULL,
  `status` TEXT NOT NULL DEFAULT '0',
  `date_created` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

INSERT OR IGNORE INTO `department_list` (`department_id`, `name`, `status`, `date_created`) VALUES
(1, 'Information Technology', '1', '2022-02-10 07:38:48'),
(2, 'Human Resource Dept', '1', '2022-02-10 07:39:04'),
(3, 'Marketing', '1', '2022-02-10 07:39:09'),
(4, 'Graphic Design', '1', '2022-02-10 07:39:22'),
(5, 'Engineering', '1', '2022-02-10 07:39:27');

CREATE TABLE IF NOT EXISTS `designation_list` (
  `designation_id` INTEGER PRIMARY KEY AUTOINCREMENT,
  `name` TEXT NOT NULL,
  `status` TEXT NOT NULL DEFAULT '0',
  `date_created` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

INSERT OR IGNORE INTO `designation_list` (`designation_id`, `name`, `status`, `date_created`) VALUES
(1, 'Manager', '1', '2022-02-10 07:39:36'),
(2, 'Sr. Developer', '1', '2022-02-10 07:39:45'),
(3, 'Jr. Developer', '1', '2022-02-10 07:39:51'),
(4, 'Full Stack Developer', '1', '2022-02-10 07:39:57'),
(5, 'Supervisor', '1', '2022-02-10 07:40:02'),
(6, 'Project Manager', '1', '2022-02-10 07:40:11'),
(7, 'Operation Manager', '1', '2022-02-10 07:40:20');

CREATE TABLE IF NOT EXISTS `employee_list` (
  `employee_id` INTEGER PRIMARY KEY AUTOINCREMENT,
  `code` TEXT NOT NULL,
  `firstname` TEXT NOT NULL,
  `lastname` TEXT NOT NULL,
  `middlename` TEXT DEFAULT NULL,
  `gender` TEXT NOT NULL,
  `dob` TEXT NOT NULL,
  `email` TEXT NOT NULL,
  `contact` TEXT NOT NULL,
  `address` TEXT NOT NULL,
  `department_id` INTEGER NOT NULL,
  `designation_id` INTEGER NOT NULL,
  `monthly_salary` REAL NOT NULL DEFAULT 0,
  `status` TEXT NOT NULL DEFAULT '0',
  `date_created` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`designation_id`) REFERENCES `designation_list` (`designation_id`) ON DELETE CASCADE,
  FOREIGN KEY (`department_id`) REFERENCES `department_list` (`department_id`) ON DELETE CASCADE
);

INSERT OR IGNORE INTO `employee_list` (`employee_id`, `code`, `firstname`, `lastname`, `middlename`, `gender`, `dob`, `email`, `contact`, `address`, `department_id`, `designation_id`, `monthly_salary`, `status`, `date_created`) VALUES
(1, '23140623', 'Johnny', 'Smith', 'D', 'Male', '1990-06-23', 'jsmith@sample', '09123456789', 'This is a sample Address only', 5, 4, 25000, '1', '2022-02-10 07:50:31');

CREATE TABLE IF NOT EXISTS `payroll_list` (
  `payroll_id` INTEGER PRIMARY KEY AUTOINCREMENT,
  `payroll_type` INTEGER NOT NULL DEFAULT 1,
  `employee_id` INTEGER NOT NULL,
  `payroll_month` TEXT NOT NULL,
  `monthly_rate` REAL NOT NULL DEFAULT 0,
  `daily_rate` REAL NOT NULL DEFAULT 0,
  `hourly` REAL NOT NULL DEFAULT 0,
  `per_minute` REAL NOT NULL DEFAULT 0,
  `no_present` REAL NOT NULL DEFAULT 0,
  `no_absences` REAL NOT NULL DEFAULT 0,
  `late_undertime` REAL NOT NULL DEFAULT 0,
  `ot_min` REAL NOT NULL DEFAULT 0,
  `gross_income` REAL NOT NULL DEFAULT 0,
  `taxable_income` REAL NOT NULL DEFAULT 0,
  `nontaxable_income` REAL NOT NULL DEFAULT 0,
  `total_deduction` REAL NOT NULL DEFAULT 0,
  `total_earnings` REAL NOT NULL DEFAULT 0,
  `withholding_tax` REAL NOT NULL DEFAULT 0,
  `net_pay` REAL NOT NULL DEFAULT 0,
  `date_created` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`employee_id`) REFERENCES `employee_list` (`employee_id`) ON DELETE CASCADE
);

INSERT OR IGNORE INTO `payroll_list` (`payroll_id`, `payroll_type`, `employee_id`, `payroll_month`, `monthly_rate`, `daily_rate`, `hourly`, `per_minute`, `no_present`, `no_absences`, `late_undertime`, `ot_min`, `gross_income`, `taxable_income`, `nontaxable_income`, `total_deduction`, `total_earnings`, `withholding_tax`, `net_pay`, `date_created`) VALUES
(2, 2, 1, '2022-01', 25000, 1136.364, 142.046, 2.367, 11, 0, 15, 480, 16600.659, 14600.659, 2000, 2279, 3000, 2920.132, 14321.659, '2022-02-10 07:57:58');

CREATE TABLE IF NOT EXISTS `deduction_list` (
  `id` INTEGER PRIMARY KEY AUTOINCREMENT,
  `payroll_id` INTEGER NOT NULL,
  `name` TEXT NOT NULL,
  `amount` REAL NOT NULL DEFAULT 0,
  `date_created` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`payroll_id`) REFERENCES `payroll_list` (`payroll_id`) ON DELETE CASCADE
);

INSERT OR IGNORE INTO `deduction_list` (`id`, `payroll_id`, `name`, `amount`, `date_created`) VALUES
(5, 2, 'Cash Advance', 1500, '2022-02-10 08:01:37'),
(6, 2, 'SSS', 300, '2022-02-10 08:01:37'),
(7, 2, 'HMDF', 100, '2022-02-10 08:01:37'),
(8, 2, 'PhilHealth', 379, '2022-02-10 08:01:37');

CREATE TABLE IF NOT EXISTS `earning_list` (
  `id` INTEGER PRIMARY KEY AUTOINCREMENT,
  `payroll_id` INTEGER NOT NULL,
  `name` TEXT NOT NULL,
  `amount` REAL NOT NULL DEFAULT 0,
  `taxable` INTEGER NOT NULL DEFAULT 1,
  `date_created` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`payroll_id`) REFERENCES `payroll_list` (`payroll_id`) ON DELETE CASCADE
);

INSERT OR IGNORE INTO `earning_list` (`id`, `payroll_id`, `name`, `amount`, `taxable`, `date_created`) VALUES
(3, 2, 'Earnings 1', 1000, 1, '2022-02-10 08:01:37'),
(4, 2, 'Non-Taxable Earnings 1', 2000, 0, '2022-02-10 08:01:37');

CREATE TABLE IF NOT EXISTS `settings_list` (
  `meta_field` TEXT NOT NULL,
  `meta_value` TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS `tax_table_list` (
  `tax_id` INTEGER PRIMARY KEY AUTOINCREMENT,
  `payroll_type` INTEGER NOT NULL DEFAULT 1,
  `range_from` REAL NOT NULL DEFAULT 0,
  `range_to` REAL NOT NULL DEFAULT 0,
  `fixed_tax` REAL NOT NULL DEFAULT 0,
  `percentage_over` REAL NOT NULL DEFAULT 0,
  `effective_date` TEXT NOT NULL,
  `date_created` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

INSERT OR IGNORE INTO `tax_table_list` (`tax_id`, `payroll_type`, `range_from`, `range_to`, `fixed_tax`, `percentage_over`, `effective_date`, `date_created`) VALUES
(1, 2, 0, 10417, 0, 0, '2022-01-01', '2022-02-10 07:43:16'),
(2, 1, 0, 20833, 0, 0, '2022-01-01', '2022-02-10 07:43:30'),
(3, 1, 20834, 33332, 0, 20, '2022-01-01', '2022-02-10 07:43:54'),
(4, 2, 10418, 166660, 0, 20, '2022-01-01', '2022-02-10 07:44:10'),
(5, 1, 33333, 66666, 2500, 25, '2022-01-01', '2022-02-10 07:44:31'),
(6, 2, 16667, 33332, 1250, 25, '2022-01-01', '2022-02-10 07:44:50'),
(7, 2, 0, 8000, 500, 5, '2022-01-01', '2022-02-10 07:45:24'),
(8, 1, 0, 18000, 1000, 10, '2022-01-01', '2022-02-10 07:45:44');
