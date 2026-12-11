Create  database Borewells_db;
use Borewells_Db;
-- 1. Clients
CREATE TABLE Clients (
    ClientID       INT AUTO_INCREMENT PRIMARY KEY,
    ClientName     VARCHAR(100) NOT NULL,
    ClientType     VARCHAR(20) NOT NULL,
    Phone          VARCHAR(15) NOT NULL UNIQUE,
    City           VARCHAR(50) NOT NULL,
    RegisteredDate DATE DEFAULT (CURRENT_DATE),
    CONSTRAINT chk_client_type CHECK (ClientType IN ('Individual','Agriculture','Industrial','Government'))
);

-- 2. Sites
CREATE TABLE Sites (
    SiteID            INT AUTO_INCREMENT PRIMARY KEY,
    ClientID          INT NOT NULL,
    Location          VARCHAR(100) NOT NULL,
    District          VARCHAR(50) NOT NULL,
    SoilType          VARCHAR(30) NOT NULL,
    WaterTableDepthFt INT NOT NULL,
    CONSTRAINT fk_site_client FOREIGN KEY (ClientID) REFERENCES Clients(ClientID),
    CONSTRAINT chk_soil CHECK (SoilType IN ('Clay','Sandy','Rocky','Black Soil','Red Soil')),
    CONSTRAINT chk_water CHECK (WaterTableDepthFt > 0)
);

-- 3. Rigs
CREATE TABLE Rigs (
    RigID        INT AUTO_INCREMENT PRIMARY KEY,
    RigName      VARCHAR(50) NOT NULL UNIQUE,
    RigType      VARCHAR(30) NOT NULL,
    CapacityFt   INT NOT NULL,
    PurchaseDate DATE NOT NULL,
    Status       VARCHAR(20) NOT NULL DEFAULT 'Available',
    CONSTRAINT chk_rig_type CHECK (RigType IN ('Rotary','DTH','Hybrid')),
    CONSTRAINT chk_rig_cap CHECK (CapacityFt > 0),
    CONSTRAINT chk_rig_status CHECK (Status IN ('Available','In Use','Maintenance'))
);

-- 4. Employees
CREATE TABLE Employees (
    EmployeeID  INT AUTO_INCREMENT PRIMARY KEY,
    EmpName     VARCHAR(100) NOT NULL,
    Role        VARCHAR(30) NOT NULL,
    Phone       VARCHAR(15) UNIQUE,
    HireDate    DATE NOT NULL,
    DailyWage   DECIMAL(8,2) NOT NULL,
    CONSTRAINT chk_emp_role CHECK (Role IN ('Supervisor','Driller','Operator','Helper')),
    CONSTRAINT chk_emp_wage CHECK (DailyWage >= 0)
);

-- 5. Projects
CREATE TABLE Projects (
    ProjectID       INT AUTO_INCREMENT PRIMARY KEY,
    SiteID          INT NOT NULL,
    RigID           INT NOT NULL,
    StartDate       DATE NOT NULL,
    EndDate         DATE NULL,
    PlannedDepthFt  INT NOT NULL,
    ActualDepthFt   INT NULL,
    CasingType      VARCHAR(20) NOT NULL,
    WaterYieldLPH   DECIMAL(8,2) NULL,
    Status          VARCHAR(20) NOT NULL DEFAULT 'Planned',
    QuotedAmount    DECIMAL(12,2) NOT NULL,
    CONSTRAINT fk_proj_site FOREIGN KEY (SiteID) REFERENCES Sites(SiteID),
    CONSTRAINT fk_proj_rig  FOREIGN KEY (RigID)  REFERENCES Rigs(RigID),
    CONSTRAINT chk_proj_dates  CHECK (EndDate IS NULL OR EndDate >= StartDate),
    CONSTRAINT chk_proj_depth  CHECK (PlannedDepthFt > 0),
    CONSTRAINT chk_proj_casing CHECK (CasingType IN ('PVC','MS','None')),
    CONSTRAINT chk_proj_status CHECK (Status IN ('Planned','In Progress','Completed','Cancelled')),
    CONSTRAINT chk_proj_amount CHECK (QuotedAmount > 0)
);

-- 6. ProjectCrew (resolves many-to-many between Projects and Employees)
CREATE TABLE ProjectCrew (
    ProjectID      INT NOT NULL,
    EmployeeID     INT NOT NULL,
    RoleOnProject  VARCHAR(30) NOT NULL,
    DaysWorked     INT NOT NULL DEFAULT 0,
    PRIMARY KEY (ProjectID, EmployeeID),
    CONSTRAINT fk_crew_project  FOREIGN KEY (ProjectID)  REFERENCES Projects(ProjectID),
    CONSTRAINT fk_crew_employee FOREIGN KEY (EmployeeID) REFERENCES Employees(EmployeeID),
    CONSTRAINT chk_crew_days CHECK (DaysWorked >= 0)
);

-- 7. Payments
CREATE TABLE Payments (
    PaymentID    INT AUTO_INCREMENT PRIMARY KEY,
    ProjectID    INT NOT NULL,
    PaymentDate  DATE NOT NULL,
    Amount       DECIMAL(12,2) NOT NULL,
    PaymentMode  VARCHAR(20) NOT NULL,
    CONSTRAINT fk_pay_project FOREIGN KEY (ProjectID) REFERENCES Projects(ProjectID),
    CONSTRAINT chk_pay_amount CHECK (Amount > 0),
    CONSTRAINT chk_pay_mode CHECK (PaymentMode IN ('Cash','UPI','Bank Transfer','Cheque'))
);



-- 1. Clients (15 rows)
INSERT INTO Clients (ClientName, ClientType, Phone, City, RegisteredDate) VALUES
('Ramesh Naidu',              'Individual',  '9840011101', 'Chennai',            '2023-01-15'),
('Lakshmi Narayanan',         'Agriculture', '9840011102', 'Coimbatore',         '2023-02-20'),
('Venkatesh Reddy',           'Agriculture', '9840011103', 'Hyderabad',          '2023-04-11'),
('Suresh Gowda',              'Agriculture', '9840011104', 'Mysuru',             '2023-06-05'),
('Anitha Krishnan',           'Individual',  '9840011105', 'Madurai',            '2023-07-19'),
('Murugan Textiles Pvt Ltd',  'Industrial',  '9840011106', 'Tiruppur',           '2023-09-01'),
('Karthik Subramanian',       'Individual',  '9840011107', 'Bengaluru',          '2023-10-12'),
('Srinivas Rao',              'Agriculture', '9840011108', 'Vijayawada',         '2023-11-23'),
('Padmavathi Devi',           'Individual',  '9840011109', 'Tirupati',           '2024-01-08'),
('Rajeshwari Agro Farms',     'Agriculture', '9840011110', 'Salem',              '2024-02-14'),
('Mohan Das',                 'Individual',  '9840011111', 'Kochi',              '2024-03-30'),
('Thanjavur Panchayat Office','Government',  '9840011112', 'Thanjavur',          '2024-05-17'),
('Harish Shetty',             'Industrial',  '9840011113', 'Mangaluru',          '2024-06-25'),
('Bhaskar Raju',              'Agriculture', '9840011114', 'Guntur',             '2024-08-09'),
('Deepa Nair',                'Individual',  '9840011115', 'Thiruvananthapuram', '2024-09-21');

-- 2. Sites (16 rows; client 2 has two sites)
INSERT INTO Sites (ClientID, Location, District, SoilType, WaterTableDepthFt) VALUES
(1,  'Anna Nagar',               'Chennai',             'Red Soil',   180),
(2,  'Pollachi Road Farm',       'Coimbatore',          'Red Soil',   220),
(3,  'Shamshabad Farm Land',     'Ranga Reddy',         'Rocky',      350),
(4,  'Hunsur Road Farm',         'Mysuru',              'Red Soil',   200),
(5,  'K Pudur',                  'Madurai',             'Black Soil', 150),
(6,  'Avinashi Road Mill',       'Tiruppur',            'Red Soil',   300),
(7,  'Whitefield',               'Bengaluru Urban',     'Rocky',      400),
(8,  'Gannavaram Farm',          'Krishna',             'Black Soil', 120),
(9,  'Renigunta Road',           'Tirupati',            'Rocky',      380),
(10, 'Omalur Farm',              'Salem',               'Red Soil',   250),
(11, 'Edappally',                'Ernakulam',           'Sandy',       60),
(12, 'Orathanadu Panchayat',     'Thanjavur',           'Clay',        90),
(13, 'Bajpe Industrial Area',    'Dakshina Kannada',    'Rocky',      320),
(14, 'Tenali Farm',              'Guntur',              'Black Soil', 110),
(15, 'Kowdiar',                  'Thiruvananthapuram',  'Sandy',       70),
(2,  'Sulur Farm',               'Coimbatore',          'Red Soil',   210);

-- 3. Rigs (8 rows)
INSERT INTO Rigs (RigName, RigType, CapacityFt, PurchaseDate, Status) VALUES
('Rig-TN-01', 'Rotary', 600, '2018-05-10', 'Available'),
('Rig-TN-02', 'DTH',    500, '2019-08-22', 'Available'),
('Rig-KA-01', 'Rotary', 700, '2020-01-15', 'Maintenance'),
('Rig-KA-02', 'DTH',    450, '2021-03-03', 'In Use'),
('Rig-AP-01', 'Hybrid', 800, '2021-11-18', 'Available'),
('Rig-TS-01', 'DTH',    550, '2022-06-27', 'In Use'),
('Rig-KL-01', 'Rotary', 400, '2022-09-09', 'Available'),
('Rig-TN-03', 'Hybrid', 900, '2023-02-14', 'Available');

-- 4. Employees (15 rows)
INSERT INTO Employees (EmpName, Role, Phone, HireDate, DailyWage) VALUES
('Arumugam Pillai',     'Supervisor', '9876500001', '2019-03-10', 1200.00),
('Krishnamurthy Iyer',  'Supervisor', '9876500002', '2020-06-01', 1150.00),
('Basavaraj Patil',     'Supervisor', '9876500003', '2020-09-14', 1100.00),
('Selvam Rajan',        'Driller',    '9876500004', '2019-07-22',  950.00),
('Manjunath Hegde',     'Driller',    '9876500005', '2020-02-17',  900.00),
('Prasad Chowdary',     'Driller',    '9876500006', '2021-01-05',  950.00),
('Anand Kumar',         'Driller',    '9876500007', '2021-08-30',  920.00),
('Dinesh Babu',         'Operator',   '9876500008', '2020-11-11',  800.00),
('Ravi Teja',           'Operator',   '9876500009', '2021-04-19',  780.00),
('Gopalakrishnan',      'Operator',   '9876500010', '2021-10-02',  800.00),
('Siddappa Naik',       'Operator',   '9876500011', '2022-03-25',  760.00),
('Muthu Kumar',         'Helper',     '9876500012', '2022-05-16',  550.00),
('Sathish Reddy',       'Helper',     '9876500013', '2022-08-08',  520.00),
('Jayaram Shetty',      'Helper',     '9876500014', '2023-01-23',  540.00),
('Vignesh Pandian',     'Helper',     '9876500015', '2023-06-12',  500.00);

-- 5. Projects (16 rows; one per site)
INSERT INTO Projects (SiteID, RigID, StartDate, EndDate, PlannedDepthFt, ActualDepthFt, CasingType, WaterYieldLPH, Status, QuotedAmount) VALUES
(1,  1, '2025-01-10', '2025-01-14', 400, 420, 'PVC',  3500.00, 'Completed',   85000.00),
(2,  2, '2025-02-05', '2025-02-09', 350, 340, 'PVC',  4200.00, 'Completed',   72000.00),
(3,  5, '2025-02-20', '2025-02-26', 600, 610, 'MS',   2800.00, 'Completed',  140000.00),
(4,  3, '2025-03-12', '2025-03-16', 450, 450, 'PVC',  5000.00, 'Completed',   95000.00),
(5,  1, '2025-04-02', '2025-04-05', 300, 310, 'PVC',  3000.00, 'Completed',   60000.00),
(6,  8, '2025-05-15', '2025-05-22', 800, 820, 'MS',   6500.00, 'Completed',  220000.00),
(7,  3, '2025-06-10', '2025-06-13', 350, 360, 'PVC',  2500.00, 'Completed',   70000.00),
(8,  5, '2025-07-01', '2025-07-07', 550, 540, 'MS',   4800.00, 'Completed',  125000.00),
(9,  6, '2025-08-08', '2025-08-12', 400, 410, 'PVC',  3300.00, 'Completed',   82000.00),
(10, 2, '2025-09-03', '2025-09-08', 500, 520, 'PVC',  4000.00, 'Completed',  105000.00),
(11, 7, '2025-10-14', '2025-10-17', 300, 300, 'None', 2000.00, 'Completed',   55000.00),
(12, 1, '2025-11-04', '2025-11-10', 600, 600, 'MS',   5500.00, 'Completed',  150000.00),
(13, 4, '2026-11-16', NULL,         450, NULL, 'PVC',  NULL,    'In Progress',  98000.00),
(14, 6, '2026-11-25', NULL,         500, NULL, 'PVC',  NULL,    'In Progress', 110000.00),
(15, 7, '2026-12-20', NULL,         350, NULL, 'None', NULL,    'Planned',      65000.00),
(16, 2, '2026-10-05', NULL,         400, NULL, 'PVC',  NULL,    'Cancelled',    78000.00);

-- 6. ProjectCrew (22 rows)
INSERT INTO ProjectCrew (ProjectID, EmployeeID, RoleOnProject, DaysWorked) VALUES
(1, 1, 'Supervisor', 4), (1, 4, 'Driller', 4),  (1, 12, 'Helper', 4),
(2, 2, 'Supervisor', 4), (2, 5, 'Driller', 4),  (2, 13, 'Helper', 4),
(3, 3, 'Supervisor', 6), (3, 6, 'Driller', 6),  (3, 8,  'Operator', 6),
(4, 3, 'Supervisor', 4), (4, 5, 'Driller', 4),  (4, 11, 'Operator', 4),
(5, 1, 'Supervisor', 3), (5, 7, 'Driller', 3),  (5, 14, 'Helper', 3),
(6, 2, 'Supervisor', 7), (6, 4, 'Driller', 7),  (6, 9,  'Operator', 7),
(13, 3, 'Supervisor', 10), (13, 5, 'Driller', 10),
(14, 2, 'Supervisor', 8),  (14, 6, 'Driller', 8);

-- 7. Payments (22 rows)
INSERT INTO Payments (ProjectID, PaymentDate, Amount, PaymentMode) VALUES
(1,  '2025-01-10',  40000.00, 'UPI'),
(1,  '2025-01-15',  45000.00, 'Bank Transfer'),
(2,  '2025-02-10',  72000.00, 'Cash'),
(3,  '2025-02-20',  70000.00, 'Bank Transfer'),
(3,  '2025-02-27',  70000.00, 'Cheque'),
(4,  '2025-03-12',  50000.00, 'UPI'),
(4,  '2025-03-17',  45000.00, 'UPI'),
(5,  '2025-04-02',  30000.00, 'Cash'),
(5,  '2025-04-06',  30000.00, 'Cash'),
(6,  '2025-05-15', 100000.00, 'Bank Transfer'),
(6,  '2025-05-23', 120000.00, 'Bank Transfer'),
(7,  '2025-06-14',  70000.00, 'UPI'),
(8,  '2025-07-01',  60000.00, 'Cheque'),
(8,  '2025-07-08',  40000.00, 'Bank Transfer'),
(9,  '2025-08-13',  82000.00, 'UPI'),
(10, '2025-09-03',  50000.00, 'Cash'),
(10, '2025-09-09',  55000.00, 'UPI'),
(12, '2025-11-04',  75000.00, 'Bank Transfer'),
(13, '2026-11-16',  30000.00, 'UPI'),
(14, '2026-11-25',  40000.00, 'Bank Transfer');





    
    
    