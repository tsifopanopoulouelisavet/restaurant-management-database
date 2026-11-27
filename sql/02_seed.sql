-- Deterministic fictional demonstration data; prices are not real restaurant prices.

PRAGMA foreign_keys = ON;

BEGIN;

-- Restaurant: 2 rows

INSERT INTO Restaurant VALUES
(1, 'Central Branch', 'Turku', 'Example Street 10'),
(2, 'Harbour Branch', 'Turku', 'Sample Road 20');

-- Employee: 8 rows

INSERT INTO Employee VALUES
(1, 'Anna Example', 1),
(2, 'Mikko Example', 1),
(3, 'Sara Example', 1),
(4, 'Leo Example', 1),
(5, 'Emma Example', 1),
(6, 'Noah Example', 2),
(7, 'Ella Example', 2),
(8, 'Oliver Example', 2);

-- StaffRole: 4 rows

INSERT INTO StaffRole VALUES
(1, 'Waiter'),
(2, 'Cook'),
(3, 'Manager'),
(4, 'Cleaner');

-- EmployeeRole: 10 rows

INSERT INTO EmployeeRole VALUES
(1, 1),
(1, 3),
(2, 2),
(3, 1),
(4, 4),
(5, 3),
(6, 1),
(7, 2),
(8, 3),
(8, 1);

-- Shift: 10 rows

INSERT INTO Shift VALUES
(1, 1, 1, '2026-11-20 10:00:00', '2026-11-20 22:00:00'),
(2, 2, 2, '2026-11-20 10:00:00', '2026-11-20 22:00:00'),
(3, 3, 1, '2026-11-20 10:00:00', '2026-11-20 22:00:00'),
(4, 4, 4, '2026-11-20 08:00:00', '2026-11-20 12:00:00'),
(5, 5, 3, '2026-11-20 10:00:00', '2026-11-20 18:00:00'),
(6, 6, 1, '2026-11-20 10:00:00', '2026-11-20 22:00:00'),
(7, 7, 2, '2026-11-20 10:00:00', '2026-11-20 22:00:00'),
(8, 8, 3, '2026-11-20 10:00:00', '2026-11-20 22:00:00'),
(9, 1, 1, '2026-11-21 10:00:00', '2026-11-21 22:00:00'),
(10, 6, 1, '2026-11-21 10:00:00', '2026-11-21 22:00:00');

-- DiningTable: 8 rows

INSERT INTO DiningTable VALUES
(1, 1, 1, 2),
(2, 1, 2, 4),
(3, 1, 3, 4),
(4, 1, 4, 6),
(5, 1, 5, 10),
(6, 2, 1, 2),
(7, 2, 2, 4),
(8, 2, 3, 8);

-- MenuCategory: 5 rows

INSERT INTO MenuCategory VALUES
(1, 'Starters'),
(2, 'Main courses'),
(3, 'Side dishes'),
(4, 'Desserts'),
(5, 'Drinks');

-- MenuItem: 50 rows

INSERT INTO MenuItem VALUES
(1, 'Tomato soup', 1, 600, 1),
(2, 'Garden salad', 1, 635, 1),
(3, 'Garlic bread', 1, 670, 1),
(4, 'Mushroom soup', 1, 705, 1),
(5, 'Bruschetta', 1, 740, 1),
(6, 'Hummus plate', 1, 775, 1),
(7, 'Vegetable skewers', 1, 810, 1),
(8, 'Onion rings', 1, 845, 1),
(9, 'Prawn starter', 1, 880, 1),
(10, 'Beetroot salad', 1, 915, 1),
(11, 'Classic burger', 2, 1400, 1),
(12, 'Vegetable burger', 2, 1435, 1),
(13, 'Grilled chicken', 2, 1470, 1),
(14, 'Salmon fillet', 2, 1505, 1),
(15, 'Mushroom pasta', 2, 1540, 1),
(16, 'Tomato pasta', 2, 1575, 1),
(17, 'Roasted vegetables', 2, 1610, 1),
(18, 'Chicken wings', 2, 1645, 1),
(19, 'Lentil curry', 2, 1680, 1),
(20, 'Steak plate', 2, 1715, 1),
(21, 'Fries', 3, 350, 1),
(22, 'Sweet potato fries', 3, 385, 1),
(23, 'Side salad', 3, 420, 1),
(24, 'Roasted potatoes', 3, 455, 1),
(25, 'Steamed rice', 3, 490, 1),
(26, 'Grilled corn', 3, 525, 1),
(27, 'Coleslaw', 3, 560, 1),
(28, 'Green beans', 3, 595, 1),
(29, 'Mashed potatoes', 3, 630, 1),
(30, 'Bread basket', 3, 665, 1),
(31, 'Chocolate cake', 4, 650, 1),
(32, 'Berry cheesecake', 4, 685, 1),
(33, 'Vanilla ice cream', 4, 720, 1),
(34, 'Apple pie', 4, 755, 1),
(35, 'Fruit salad', 4, 790, 1),
(36, 'Chocolate mousse', 4, 825, 1),
(37, 'Berry sorbet', 4, 860, 1),
(38, 'Pancakes', 4, 895, 1),
(39, 'Cinnamon pudding', 4, 930, 1),
(40, 'Lemon tart', 4, 965, 1),
(41, 'Still water', 5, 250, 1),
(42, 'Sparkling water', 5, 285, 1),
(43, 'Cola', 5, 320, 1),
(44, 'Orange juice', 5, 355, 1),
(45, 'Apple juice', 5, 390, 1),
(46, 'Coffee', 5, 425, 1),
(47, 'Tea', 5, 460, 1),
(48, 'Lemonade', 5, 495, 1),
(49, 'Iced tea', 5, 530, 1),
(50, 'Berry smoothie', 5, 565, 0);

-- Customer: 10 rows

INSERT INTO Customer VALUES
(1, 'Guest 01', 'guest01@example.invalid'),
(2, 'Guest 02', 'guest02@example.invalid'),
(3, 'Guest 03', 'guest03@example.invalid'),
(4, 'Guest 04', 'guest04@example.invalid'),
(5, 'Guest 05', 'guest05@example.invalid'),
(6, 'Guest 06', 'guest06@example.invalid'),
(7, 'Guest 07', 'guest07@example.invalid'),
(8, 'Guest 08', 'guest08@example.invalid'),
(9, 'Guest 09', 'guest09@example.invalid'),
(10, 'Guest 10', 'guest10@example.invalid');

-- Reservation: 8 rows

INSERT INTO Reservation VALUES
(1, 1, 2, '2026-11-20 18:00:00', '2026-11-20 20:00:00', 4, 'confirmed'),
(2, 2, 3, '2026-11-20 17:00:00', '2026-11-20 19:00:00', 3, 'confirmed'),
(3, 3, 5, '2026-11-20 18:00:00', '2026-11-20 21:00:00', 10, 'confirmed'),
(4, 4, 2, '2026-11-20 20:00:00', '2026-11-20 22:00:00', 4, 'confirmed'),
(5, 5, 4, '2026-11-20 18:00:00', '2026-11-20 20:00:00', 6, 'cancelled'),
(6, 6, 7, '2026-11-20 18:00:00', '2026-11-20 20:00:00', 4, 'confirmed'),
(7, 7, 8, '2026-11-21 18:00:00', '2026-11-21 21:00:00', 8, 'confirmed'),
(8, 8, 1, '2026-11-19 12:00:00', '2026-11-19 14:00:00', 2, 'completed');

-- SpecialEvent: 2 rows

INSERT INTO SpecialEvent VALUES
(1, 3, 'Birthday dinner', 'Ten guests at one large table; fictional booking.'),
(2, 7, 'Team dinner', 'Eight guests at one table; fictional booking.');

-- SalesOrder: 25 rows

INSERT INTO SalesOrder VALUES
(1, 1, 1, '2026-11-20 11:15:00', 'paid'),
(2, 2, 3, '2026-11-20 12:15:00', 'paid'),
(3, 3, 1, '2026-11-20 13:15:00', 'paid'),
(4, 4, 3, '2026-11-20 14:15:00', 'paid'),
(5, 5, 1, '2026-11-20 15:15:00', 'cancelled'),
(6, 6, 6, '2026-11-20 16:15:00', 'paid'),
(7, 7, 6, '2026-11-20 17:15:00', 'paid'),
(8, 8, 6, '2026-11-20 18:15:00', 'paid'),
(9, 1, 1, '2026-11-20 19:15:00', 'paid'),
(10, 2, 3, '2026-11-20 11:15:00', 'paid'),
(11, 3, 1, '2026-11-20 12:15:00', 'paid'),
(12, 4, 3, '2026-11-20 13:15:00', 'paid'),
(13, 5, 1, '2026-11-20 14:15:00', 'paid'),
(14, 6, 6, '2026-11-20 15:15:00', 'paid'),
(15, 7, 6, '2026-11-20 16:15:00', 'paid'),
(16, 8, 6, '2026-11-20 17:15:00', 'paid'),
(17, 1, 1, '2026-11-20 18:15:00', 'paid'),
(18, 2, 3, '2026-11-20 19:15:00', 'paid'),
(19, 3, 1, '2026-11-20 11:15:00', 'paid'),
(20, 4, 3, '2026-11-20 12:15:00', 'paid'),
(21, 1, 9, '2026-11-21 13:15:00', 'paid'),
(22, 6, 10, '2026-11-21 14:15:00', 'paid'),
(23, 1, 9, '2026-11-21 15:15:00', 'paid'),
(24, 6, 10, '2026-11-21 16:15:00', 'paid'),
(25, 1, 9, '2026-11-21 17:15:00', 'open');

-- OrderItem: 50 rows

INSERT INTO OrderItem VALUES
(1, 11, 2, 1400),
(1, 41, 2, 250),
(2, 12, 3, 1435),
(2, 42, 1, 285),
(3, 13, 1, 1470),
(3, 43, 2, 320),
(4, 14, 2, 1505),
(4, 44, 1, 355),
(5, 15, 3, 1540),
(5, 45, 2, 390),
(6, 16, 1, 1575),
(6, 46, 1, 425),
(7, 17, 2, 1610),
(7, 47, 2, 460),
(8, 18, 3, 1645),
(8, 48, 1, 495),
(9, 19, 1, 1680),
(9, 49, 2, 530),
(10, 20, 2, 1715),
(10, 41, 1, 250),
(11, 11, 3, 1400),
(11, 42, 2, 285),
(12, 12, 1, 1435),
(12, 43, 1, 320),
(13, 13, 2, 1470),
(13, 44, 2, 355),
(14, 14, 3, 1505),
(14, 45, 1, 390),
(15, 15, 1, 1540),
(15, 46, 2, 425),
(16, 16, 2, 1575),
(16, 47, 1, 460),
(17, 17, 3, 1610),
(17, 48, 2, 495),
(18, 18, 1, 1645),
(18, 49, 1, 530),
(19, 19, 2, 1680),
(19, 41, 2, 250),
(20, 20, 3, 1715),
(20, 42, 1, 285),
(21, 11, 1, 1400),
(21, 43, 2, 320),
(22, 12, 2, 1435),
(22, 44, 1, 355),
(23, 13, 3, 1470),
(23, 45, 2, 390),
(24, 14, 1, 1505),
(24, 46, 1, 425),
(25, 15, 2, 1540),
(25, 47, 2, 460);

COMMIT;
