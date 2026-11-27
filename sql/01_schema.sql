PRAGMA foreign_keys = ON;
BEGIN;
CREATE TABLE Restaurant (
 RestaurantID INTEGER PRIMARY KEY,
 RestaurantName TEXT NOT NULL,
 City TEXT NOT NULL,
 Address TEXT NOT NULL
);
CREATE TABLE Employee (
 EmployeeID INTEGER PRIMARY KEY,
 EmployeeName TEXT NOT NULL,
 RestaurantID INTEGER NOT NULL REFERENCES Restaurant(RestaurantID)
);
CREATE TABLE StaffRole (
 RoleID INTEGER PRIMARY KEY,
 RoleName TEXT NOT NULL UNIQUE
);
CREATE TABLE EmployeeRole (
 EmployeeID INTEGER NOT NULL REFERENCES Employee(EmployeeID),
 RoleID INTEGER NOT NULL REFERENCES StaffRole(RoleID),
 PRIMARY KEY (EmployeeID, RoleID)
);
CREATE TABLE Shift (
 ShiftID INTEGER PRIMARY KEY,
 EmployeeID INTEGER NOT NULL,
 RoleID INTEGER NOT NULL,
 StartAt TEXT NOT NULL CHECK (datetime(StartAt) IS NOT NULL AND StartAt = strftime('%Y-%m-%d %H:%M:%S', StartAt)),
 EndAt TEXT NOT NULL CHECK (datetime(EndAt) IS NOT NULL AND EndAt = strftime('%Y-%m-%d %H:%M:%S', EndAt)),
 CHECK (EndAt > StartAt),
 FOREIGN KEY (EmployeeID, RoleID) REFERENCES EmployeeRole(EmployeeID, RoleID)
);
CREATE TABLE DiningTable (
 TableID INTEGER PRIMARY KEY,
 RestaurantID INTEGER NOT NULL REFERENCES Restaurant(RestaurantID),
 TableNumber INTEGER NOT NULL CHECK (TableNumber > 0),
 Seats INTEGER NOT NULL CHECK (Seats > 0),
 UNIQUE (RestaurantID, TableNumber)
);
CREATE TABLE MenuCategory (
 CategoryID INTEGER PRIMARY KEY,
 CategoryName TEXT NOT NULL UNIQUE
);
CREATE TABLE MenuItem (
 ItemID INTEGER PRIMARY KEY,
 ItemName TEXT NOT NULL UNIQUE,
 CategoryID INTEGER NOT NULL REFERENCES MenuCategory(CategoryID),
 PriceCents INTEGER NOT NULL CHECK (typeof(PriceCents) = 'integer' AND PriceCents >= 0),
 IsAvailable INTEGER NOT NULL DEFAULT 1 CHECK (IsAvailable IN (0, 1))
);
CREATE TABLE Customer (
 CustomerID INTEGER PRIMARY KEY,
 CustomerName TEXT NOT NULL,
 Email TEXT NOT NULL UNIQUE
);
CREATE TABLE Reservation (
 ReservationID INTEGER PRIMARY KEY,
 CustomerID INTEGER NOT NULL REFERENCES Customer(CustomerID),
 TableID INTEGER NOT NULL REFERENCES DiningTable(TableID),
 StartAt TEXT NOT NULL CHECK (datetime(StartAt) IS NOT NULL AND StartAt = strftime('%Y-%m-%d %H:%M:%S', StartAt)),
 EndAt TEXT NOT NULL CHECK (datetime(EndAt) IS NOT NULL AND EndAt = strftime('%Y-%m-%d %H:%M:%S', EndAt)),
 PartySize INTEGER NOT NULL CHECK (PartySize > 0),
 Status TEXT NOT NULL DEFAULT 'confirmed' CHECK (Status IN ('confirmed', 'completed', 'cancelled')),
 CHECK (EndAt > StartAt)
);
CREATE TABLE SpecialEvent (
 EventID INTEGER PRIMARY KEY,
 ReservationID INTEGER NOT NULL UNIQUE REFERENCES Reservation(ReservationID),
 EventName TEXT NOT NULL,
 Description TEXT NOT NULL
);
CREATE TABLE SalesOrder (
 OrderID INTEGER PRIMARY KEY,
 TableID INTEGER NOT NULL REFERENCES DiningTable(TableID),
 ShiftID INTEGER NOT NULL REFERENCES Shift(ShiftID),
 OrderAt TEXT NOT NULL CHECK (datetime(OrderAt) IS NOT NULL AND OrderAt = strftime('%Y-%m-%d %H:%M:%S', OrderAt)),
 Status TEXT NOT NULL DEFAULT 'open' CHECK (Status IN ('open', 'paid', 'cancelled'))
);
CREATE TABLE OrderItem (
 OrderID INTEGER NOT NULL REFERENCES SalesOrder(OrderID) ON DELETE CASCADE,
 ItemID INTEGER NOT NULL REFERENCES MenuItem(ItemID),
 Quantity INTEGER NOT NULL CHECK (typeof(Quantity) = 'integer' AND Quantity > 0),
 UnitPriceCents INTEGER NOT NULL CHECK (typeof(UnitPriceCents) = 'integer' AND UnitPriceCents >= 0),
 PRIMARY KEY (OrderID, ItemID)
);
CREATE INDEX idx_shift_employee_time ON Shift(EmployeeID, StartAt, EndAt);
CREATE INDEX idx_reservation_table_time ON Reservation(TableID, StartAt, EndAt);
CREATE INDEX idx_order_time ON SalesOrder(OrderAt);
CREATE INDEX idx_order_shift ON SalesOrder(ShiftID);
CREATE INDEX idx_orderitem_item ON OrderItem(ItemID);

-- Half-open intervals: an interval ending at 18:00 may precede one starting at 18:00.
CREATE TRIGGER shift_insert_guard BEFORE INSERT ON Shift BEGIN
 SELECT RAISE(ABORT, 'Overlapping employee shift') WHERE EXISTS (
  SELECT 1 FROM Shift s WHERE s.EmployeeID = NEW.EmployeeID
  AND NEW.StartAt < s.EndAt AND NEW.EndAt > s.StartAt);
END;
CREATE TRIGGER shift_update_guard BEFORE UPDATE ON Shift BEGIN
 SELECT RAISE(ABORT, 'Overlapping employee shift') WHERE EXISTS (
  SELECT 1 FROM Shift s WHERE s.EmployeeID = NEW.EmployeeID AND s.ShiftID <> OLD.ShiftID
  AND NEW.StartAt < s.EndAt AND NEW.EndAt > s.StartAt);
 SELECT RAISE(ABORT, 'Shift change would invalidate an order') WHERE EXISTS (
  SELECT 1 FROM SalesOrder o JOIN DiningTable t ON t.TableID = o.TableID
  JOIN Employee e ON e.EmployeeID = NEW.EmployeeID WHERE o.ShiftID = OLD.ShiftID
  AND (o.OrderAt < NEW.StartAt OR o.OrderAt >= NEW.EndAt OR t.RestaurantID <> e.RestaurantID));
END;
CREATE TRIGGER reservation_insert_guard BEFORE INSERT ON Reservation BEGIN
 SELECT RAISE(ABORT, 'Party exceeds table capacity') WHERE NEW.PartySize >
  (SELECT Seats FROM DiningTable WHERE TableID = NEW.TableID);
 SELECT RAISE(ABORT, 'Overlapping reservation') WHERE NEW.Status <> 'cancelled' AND EXISTS (
  SELECT 1 FROM Reservation r WHERE r.TableID = NEW.TableID AND r.Status <> 'cancelled'
  AND NEW.StartAt < r.EndAt AND NEW.EndAt > r.StartAt);
END;
CREATE TRIGGER reservation_update_guard BEFORE UPDATE ON Reservation BEGIN
 SELECT RAISE(ABORT, 'Party exceeds table capacity') WHERE NEW.PartySize >
  (SELECT Seats FROM DiningTable WHERE TableID = NEW.TableID);
 SELECT RAISE(ABORT, 'Overlapping reservation') WHERE NEW.Status <> 'cancelled' AND EXISTS (
  SELECT 1 FROM Reservation r WHERE r.TableID = NEW.TableID AND r.ReservationID <> OLD.ReservationID
  AND r.Status <> 'cancelled' AND NEW.StartAt < r.EndAt AND NEW.EndAt > r.StartAt);
END;
CREATE TRIGGER order_insert_guard BEFORE INSERT ON SalesOrder BEGIN
 SELECT RAISE(ABORT, 'Order outside shift or wrong branch') WHERE NOT EXISTS (
  SELECT 1 FROM Shift s JOIN Employee e ON e.EmployeeID = s.EmployeeID
  JOIN DiningTable t ON t.TableID = NEW.TableID WHERE s.ShiftID = NEW.ShiftID
  AND t.RestaurantID = e.RestaurantID AND NEW.OrderAt >= s.StartAt AND NEW.OrderAt < s.EndAt);
END;
CREATE TRIGGER order_update_guard BEFORE UPDATE ON SalesOrder BEGIN
 SELECT RAISE(ABORT, 'Order outside shift or wrong branch') WHERE NOT EXISTS (
  SELECT 1 FROM Shift s JOIN Employee e ON e.EmployeeID = s.EmployeeID
  JOIN DiningTable t ON t.TableID = NEW.TableID WHERE s.ShiftID = NEW.ShiftID
  AND t.RestaurantID = e.RestaurantID AND NEW.OrderAt >= s.StartAt AND NEW.OrderAt < s.EndAt);
END;
CREATE TRIGGER table_update_guard BEFORE UPDATE ON DiningTable BEGIN
 SELECT RAISE(ABORT, 'Capacity below existing reservation size') WHERE EXISTS (
  SELECT 1 FROM Reservation r WHERE r.TableID = OLD.TableID AND r.PartySize > NEW.Seats);
 SELECT RAISE(ABORT, 'Cannot move a table with orders to another branch')
  WHERE NEW.RestaurantID <> OLD.RestaurantID AND EXISTS (SELECT 1 FROM SalesOrder WHERE TableID = OLD.TableID);
END;
CREATE TRIGGER employee_branch_guard BEFORE UPDATE OF RestaurantID ON Employee BEGIN
 SELECT RAISE(ABORT, 'Cannot transfer employee with recorded orders')
 WHERE NEW.RestaurantID <> OLD.RestaurantID AND EXISTS (
  SELECT 1 FROM SalesOrder o JOIN Shift s ON s.ShiftID = o.ShiftID WHERE s.EmployeeID = OLD.EmployeeID);
END;
CREATE VIEW OrderSummary AS
 SELECT o.OrderID, o.OrderAt, o.Status, r.RestaurantID, r.RestaurantName,
 t.TableNumber, e.EmployeeName,
 COALESCE(SUM(oi.Quantity * oi.UnitPriceCents), 0) AS TotalCents
 FROM SalesOrder o JOIN DiningTable t ON t.TableID = o.TableID
 JOIN Restaurant r ON r.RestaurantID = t.RestaurantID
 JOIN Shift s ON s.ShiftID = o.ShiftID JOIN Employee e ON e.EmployeeID = s.EmployeeID
 LEFT JOIN OrderItem oi ON oi.OrderID = o.OrderID
 GROUP BY o.OrderID, o.OrderAt, o.Status, r.RestaurantID, r.RestaurantName, t.TableNumber, e.EmployeeName;
COMMIT;
