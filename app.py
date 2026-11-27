"""Restaurant database CLI. Python standard library only."""
import argparse
import json
import sqlite3
from datetime import datetime
from pathlib import Path

ROOT = Path(__file__).resolve().parent

def connect(path, readonly=False):
    path = Path(path).resolve()
    if not path.is_file():
        raise ValueError('Database not found. Run build_database.py first.')
    db = sqlite3.connect(path.as_uri() + ('?mode=ro' if readonly else '?mode=rw'), uri=True)
    db.execute('PRAGMA foreign_keys = ON')
    db.row_factory = sqlite3.Row
    return db

def timestamp(value):
    if datetime.strptime(value, '%Y-%m-%d %H:%M:%S').strftime('%Y-%m-%d %H:%M:%S') != value:
        raise ValueError('Use YYYY-MM-DD HH:MM:SS')
    return value

def available_tables(db, branch, start, end, party):
    timestamp(start); timestamp(end)
    if end <= start or party <= 0:
        raise ValueError('End must follow start; party must be positive.')
    return db.execute('''SELECT t.TableID, t.TableNumber, t.Seats FROM DiningTable t
        WHERE t.RestaurantID = ? AND t.Seats >= ? AND NOT EXISTS (
        SELECT 1 FROM Reservation r WHERE r.TableID = t.TableID
        AND r.Status <> 'cancelled' AND r.StartAt < ? AND r.EndAt > ?)
        ORDER BY t.Seats, t.TableNumber''', (branch, party, end, start)).fetchall()

def add_order(db, table, shift, at, items):
    timestamp(at)
    if not items or len({i for i, q in items}) != len(items):
        raise ValueError('Supply distinct menu items, each once.')
    with db:
        cursor = db.execute('INSERT INTO SalesOrder(TableID, ShiftID, OrderAt) VALUES (?, ?, ?)',
                            (table, shift, at))
        order_id = cursor.lastrowid
        for item, quantity in items:
            if type(quantity) is not int or quantity <= 0:
                raise ValueError('Quantity must be a positive integer.')
            row = db.execute('SELECT PriceCents FROM MenuItem WHERE ItemID = ? AND IsAvailable = 1', (item,)).fetchone()
            if row is None:
                raise ValueError(f'Menu item {item} is missing or unavailable.')
            db.execute('INSERT INTO OrderItem VALUES (?, ?, ?, ?)', (order_id, item, quantity, row[0]))
    return order_id

def reserve(db, customer, table, start, end, party):
    timestamp(start); timestamp(end)
    with db:
        return db.execute('''INSERT INTO Reservation(CustomerID, TableID, StartAt, EndAt, PartySize)
            VALUES (?, ?, ?, ?, ?)''', (customer, table, start, end, party)).lastrowid

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--db', type=Path, default=ROOT / 'restaurant.db')
    sub = parser.add_subparsers(dest='command', required=True)
    sub.add_parser('menu')
    sales = sub.add_parser('sales'); sales.add_argument('--date', default='2026-11-20')
    shifts = sub.add_parser('shifts'); shifts.add_argument('--date', default='2026-11-20')
    for name in ['availability', 'reserve']:
        p = sub.add_parser(name)
        p.add_argument('--start', required=True); p.add_argument('--end', required=True)
        p.add_argument('--party', type=int, required=True)
        if name == 'availability': p.add_argument('--branch', type=int, default=1)
        else:
            p.add_argument('--customer', type=int, required=True); p.add_argument('--table', type=int, required=True)
    order = sub.add_parser('add-order')
    order.add_argument('--table', type=int, required=True); order.add_argument('--shift', type=int, required=True)
    order.add_argument('--at', required=True)
    order.add_argument('--item', action='append', required=True, help='ItemID:Quantity; repeat for each item')
    args = parser.parse_args()
    db = None
    try:
        db = connect(args.db, readonly=args.command in ['menu', 'sales', 'shifts', 'availability'])
        if args.command == 'menu':
            result = db.execute('''SELECT m.ItemID, m.ItemName, c.CategoryName,
                printf('%.2f', m.PriceCents / 100.0) AS PriceEUR FROM MenuItem m
                JOIN MenuCategory c ON c.CategoryID = m.CategoryID WHERE m.IsAvailable = 1 ORDER BY m.ItemID''').fetchall()
        elif args.command == 'sales':
            datetime.strptime(args.date, '%Y-%m-%d')
            result = db.execute('''SELECT RestaurantName, COUNT(*) AS PaidOrders,
                printf('%.2f', SUM(TotalCents) / 100.0) AS RevenueEUR FROM OrderSummary
                WHERE Status = 'paid' AND OrderAt >= ? AND OrderAt < datetime(?, '+1 day')
                GROUP BY RestaurantID, RestaurantName''', (args.date + ' 00:00:00', args.date + ' 00:00:00')).fetchall()
        elif args.command == 'shifts':
            datetime.strptime(args.date, '%Y-%m-%d')
            result = db.execute('''SELECT e.EmployeeName, r.RoleName, s.StartAt, s.EndAt FROM Shift s
                JOIN Employee e ON e.EmployeeID = s.EmployeeID JOIN StaffRole r ON r.RoleID = s.RoleID
                WHERE s.StartAt < datetime(?, '+1 day') AND s.EndAt > ? ORDER BY s.StartAt, s.ShiftID''',
                (args.date + ' 00:00:00', args.date + ' 00:00:00')).fetchall()
        elif args.command == 'availability':
            result = available_tables(db, args.branch, args.start, args.end, args.party)
        elif args.command == 'reserve':
            print(json.dumps({'ReservationID': reserve(db, args.customer, args.table, args.start, args.end, args.party)})); return
        else:
            items = [tuple(map(int, item.split(':'))) for item in args.item]
            if any(len(x) != 2 for x in items): raise ValueError('Use --item ItemID:Quantity')
            print(json.dumps({'OrderID': add_order(db, args.table, args.shift, args.at, items)})); return
        print(json.dumps([dict(r) for r in result], indent=2, ensure_ascii=False))
    except (ValueError, sqlite3.Error) as exc:
        parser.exit(1, f'Error: {exc}\n')
    finally:
        if db is not None: db.close()

if __name__ == '__main__':
    main()
