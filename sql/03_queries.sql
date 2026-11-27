-- Q01: Current menu, category and price (JOIN and filtering).
SELECT m.ItemID, m.ItemName, c.CategoryName, m.PriceCents / 100.0 AS PriceEUR
FROM MenuItem m JOIN MenuCategory c ON c.CategoryID = m.CategoryID
WHERE m.IsAvailable = 1 ORDER BY m.ItemID;

-- Q02: Daily paid revenue per branch. Open/cancelled orders are excluded.
SELECT RestaurantName, COUNT(*) AS PaidOrders, SUM(TotalCents) / 100.0 AS RevenueEUR
FROM OrderSummary WHERE Status = 'paid' AND OrderAt >= '2026-11-20 00:00:00'
AND OrderAt < '2026-11-21 00:00:00'
GROUP BY RestaurantID, RestaurantName ORDER BY RestaurantID;

-- Q03: Monthly paid revenue by branch.
SELECT strftime('%Y-%m', OrderAt) AS Month, RestaurantName,
SUM(TotalCents) / 100.0 AS RevenueEUR FROM OrderSummary WHERE Status = 'paid'
GROUP BY strftime('%Y-%m', OrderAt), RestaurantID, RestaurantName ORDER BY Month, RestaurantID;

-- Q04: Employees ranked by paid orders, including employees with zero orders.
SELECT e.EmployeeID, e.EmployeeName, COUNT(o.OrderID) AS PaidOrders
FROM Employee e LEFT JOIN Shift s ON s.EmployeeID = e.EmployeeID
LEFT JOIN SalesOrder o ON o.ShiftID = s.ShiftID AND o.Status = 'paid'
GROUP BY e.EmployeeID, e.EmployeeName ORDER BY PaidOrders DESC, e.EmployeeID;

-- Q05: Items costing more than the average menu price (subquery).
SELECT ItemName, PriceCents / 100.0 AS PriceEUR FROM MenuItem
WHERE PriceCents > (SELECT AVG(PriceCents) FROM MenuItem) ORDER BY PriceCents DESC, ItemID;

-- Q06: Categories with an average menu price above EUR 10 (HAVING).
SELECT c.CategoryName, ROUND(AVG(m.PriceCents) / 100.0, 2) AS AveragePriceEUR
FROM MenuCategory c JOIN MenuItem m ON m.CategoryID = c.CategoryID
GROUP BY c.CategoryID, c.CategoryName HAVING AVG(m.PriceCents) > 1000
ORDER BY AveragePriceEUR DESC, c.CategoryID;

-- Q07: Shift schedule and working hours, datetime arithmetic supports overnight shifts.
SELECT e.EmployeeName, r.RoleName, s.StartAt, s.EndAt,
ROUND((julianday(s.EndAt) - julianday(s.StartAt)) * 24, 2) AS Hours
FROM Shift s JOIN Employee e ON e.EmployeeID = s.EmployeeID
JOIN StaffRole r ON r.RoleID = s.RoleID ORDER BY s.StartAt, s.ShiftID;

-- Q08: Available tables for four people at branch 1 on 20 November, 18:00-20:00.
SELECT t.TableID, t.TableNumber, t.Seats FROM DiningTable t
WHERE t.RestaurantID = 1 AND t.Seats >= 4 AND NOT EXISTS (
SELECT 1 FROM Reservation r WHERE r.TableID = t.TableID AND r.Status <> 'cancelled'
AND r.StartAt < '2026-11-20 20:00:00' AND r.EndAt > '2026-11-20 18:00:00')
ORDER BY t.Seats, t.TableNumber;

-- Q09: Best-selling menu items by quantity in paid orders.
SELECT m.ItemName, SUM(oi.Quantity) AS UnitsSold,
SUM(oi.Quantity * oi.UnitPriceCents) / 100.0 AS RevenueEUR
FROM OrderItem oi JOIN SalesOrder o ON o.OrderID = oi.OrderID
JOIN MenuItem m ON m.ItemID = oi.ItemID WHERE o.Status = 'paid'
GROUP BY m.ItemID, m.ItemName ORDER BY UnitsSold DESC, m.ItemID;

-- Q10: Events with customer and table details.
SELECT ev.EventName, c.CustomerName, r.StartAt, r.EndAt, r.PartySize, t.TableNumber, r.Status
FROM SpecialEvent ev JOIN Reservation r ON r.ReservationID = ev.ReservationID
JOIN Customer c ON c.CustomerID = r.CustomerID JOIN DiningTable t ON t.TableID = r.TableID
ORDER BY r.StartAt, ev.EventID;

-- Q11: Query the view directly to list individual orders with historical prices.
SELECT OrderID, OrderAt, Status, EmployeeName, TotalCents / 100.0 AS TotalEUR
FROM OrderSummary ORDER BY OrderID;
