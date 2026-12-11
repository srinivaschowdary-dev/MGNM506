use Borewells_Db;

-- Q1. Completed projects drilled deeper than 500 ft
SELECT ProjectID, SiteID, RigID, ActualDepthFt, QuotedAmount
FROM Projects
WHERE Status = 'Completed' AND ActualDepthFt > 500;

-- Q2. Clients located in Tamil Nadu cities
SELECT ClientID, ClientName, ClientType, City
FROM Clients
WHERE City IN ('Chennai','Coimbatore','Madurai','Tiruppur','Salem','Thanjavur')
ORDER BY City;

-- Q3. Employees earning more than 900 per day (highest first)
SELECT EmployeeID, EmpName, Role, DailyWage
FROM Employees
WHERE DailyWage > 900
ORDER BY DailyWage DESC;

-- Q4. Total revenue collected from each client
SELECT c.ClientID, c.ClientName, SUM(pay.Amount) AS TotalPaid
FROM Clients c
JOIN Sites s      ON s.ClientID  = c.ClientID
JOIN Projects p   ON p.SiteID    = s.SiteID
JOIN Payments pay ON pay.ProjectID = p.ProjectID
GROUP BY c.ClientID, c.ClientName
ORDER BY TotalPaid DESC;

-- Q5. Average actual drilling depth and number of finished projects per rig
SELECT r.RigName, r.RigType,
       COUNT(p.ProjectID)        AS ProjectsDone,
       ROUND(AVG(p.ActualDepthFt), 1) AS AvgDepthFt
FROM Rigs r
JOIN Projects p ON p.RigID = r.RigID
WHERE p.ActualDepthFt IS NOT NULL
GROUP BY r.RigID, r.RigName, r.RigType
ORDER BY AvgDepthFt DESC;

-- Q6. Number of projects in each status
SELECT Status, COUNT(*) AS ProjectCount
FROM Projects
GROUP BY Status;

-- Q7. Payment modes with total collections above 150000 (HAVING)
SELECT PaymentMode, COUNT(*) AS Transactions, SUM(Amount) AS TotalAmount
FROM Payments
GROUP BY PaymentMode
HAVING SUM(Amount) > 150000
ORDER BY TotalAmount DESC;

-- Q8. Full project details with client, site and rig (4-table INNER JOIN)
SELECT p.ProjectID, c.ClientName, s.Location, s.District,
       r.RigName, p.Status, p.QuotedAmount
FROM Projects p
JOIN Sites   s ON s.SiteID   = p.SiteID
JOIN Clients c ON c.ClientID = s.ClientID
JOIN Rigs    r ON r.RigID    = p.RigID
ORDER BY p.ProjectID;

-- Q9. Crew list for every project with their role and days worked
SELECT p.ProjectID, s.Location, e.EmpName, pc.RoleOnProject, pc.DaysWorked
FROM ProjectCrew pc
JOIN Projects  p ON p.ProjectID  = pc.ProjectID
JOIN Sites     s ON s.SiteID     = p.SiteID
JOIN Employees e ON e.EmployeeID = pc.EmployeeID
ORDER BY p.ProjectID, e.EmpName;

-- Q10. Every employee with number of projects worked (LEFT JOIN keeps unassigned staff with 0)
SELECT e.EmployeeID, e.EmpName, e.Role,
       COUNT(pc.ProjectID) AS ProjectsWorked,
       COALESCE(SUM(pc.DaysWorked), 0) AS TotalDays
FROM Employees e
LEFT JOIN ProjectCrew pc ON pc.EmployeeID = e.EmployeeID
GROUP BY e.EmployeeID, e.EmpName, e.Role
ORDER BY ProjectsWorked DESC;

-- Q11. Quoted vs paid vs balance for every project (LEFT JOIN keeps unpaid projects)
SELECT p.ProjectID, s.Location, p.QuotedAmount,
       COALESCE(SUM(pay.Amount), 0)                   AS TotalPaid,
       p.QuotedAmount - COALESCE(SUM(pay.Amount), 0)  AS Balance
FROM Projects p
JOIN Sites s ON s.SiteID = p.SiteID
LEFT JOIN Payments pay ON pay.ProjectID = p.ProjectID
GROUP BY p.ProjectID, s.Location, p.QuotedAmount
ORDER BY Balance DESC;

-- Q12. Projects quoted above the average quoted amount (scalar subquery)
SELECT ProjectID, SiteID, QuotedAmount
FROM Projects
WHERE QuotedAmount > (SELECT AVG(QuotedAmount) FROM Projects)
ORDER BY QuotedAmount DESC;

-- Q13. Clients whose total payments exceed the average client total (subquery in HAVING)
SELECT c.ClientID, c.ClientName, SUM(pay.Amount) AS TotalPaid
FROM Clients c
JOIN Sites s      ON s.ClientID    = c.ClientID
JOIN Projects p   ON p.SiteID      = s.SiteID
JOIN Payments pay ON pay.ProjectID = p.ProjectID
GROUP BY c.ClientID, c.ClientName
HAVING SUM(pay.Amount) > (
    SELECT AVG(client_total)
    FROM (
        SELECT SUM(pay2.Amount) AS client_total
        FROM Sites s2
        JOIN Projects p2   ON p2.SiteID     = s2.SiteID
        JOIN Payments pay2 ON pay2.ProjectID = p2.ProjectID
        GROUP BY s2.ClientID
    ) AS t
)
ORDER BY TotalPaid DESC;

-- Q14. Projects with no payment received yet (correlated NOT EXISTS)
SELECT p.ProjectID, p.Status, p.QuotedAmount
FROM Projects p
WHERE NOT EXISTS (
    SELECT 1 FROM Payments pay WHERE pay.ProjectID = p.ProjectID
);

-- Q15. Employees not assigned to any project (NOT IN)
SELECT EmployeeID, EmpName, Role
FROM Employees
WHERE EmployeeID NOT IN (SELECT EmployeeID FROM ProjectCrew);