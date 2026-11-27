"""Behaviour tests run against temporary databases, never the delivered demo file."""
import contextlib
import io
import sqlite3
import tempfile
import unittest
from pathlib import Path
from app import add_order, available_tables, connect, reserve
from build_database import build, ROOT

class DatabaseTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.path = Path(self.tmp.name) / 'test.db'
        with contextlib.redirect_stdout(io.StringIO()): build(self.path)
        self.db = connect(self.path)

    def tearDown(self):
        self.db.close(); self.tmp.cleanup()

    def rejected(self, sql, params=()):
        with self.assertRaises(sqlite3.IntegrityError):
            with self.db: self.db.execute(sql, params)

    def test_integrity(self):
        self.assertEqual(self.db.execute('PRAGMA integrity_check').fetchone()[0], 'ok')
        self.assertEqual(self.db.execute('PRAGMA foreign_key_check').fetchall(), [])
        counts = [self.db.execute(f'SELECT COUNT(*) FROM {t[0]}').fetchone()[0]
                  for t in self.db.execute("SELECT name FROM sqlite_master WHERE type='table'")]
        self.assertEqual(len(counts), 13)
        self.assertTrue(all(1 <= c <= 50 for c in counts))
        self.assertEqual(self.db.execute('SELECT COUNT(*) FROM MenuItem').fetchone()[0], 50)
        self.assertEqual(self.db.execute('SELECT COUNT(*) FROM OrderItem').fetchone()[0], 50)

    def test_foreign_key(self):
        self.rejected("INSERT INTO Employee VALUES (99, 'Invalid', 999)")

    def test_role_assignment(self):
        self.rejected("INSERT INTO Shift VALUES (99, 2, 1, '2026-11-22 10:00:00', '2026-11-22 12:00:00')")

    def test_quantity_and_integer_money(self):
        self.rejected('UPDATE OrderItem SET Quantity = 0 WHERE OrderID = 1')
        self.rejected('UPDATE OrderItem SET Quantity = 1.5 WHERE OrderID = 1')
        self.rejected('UPDATE MenuItem SET PriceCents = -1 WHERE ItemID = 1')
        self.rejected('UPDATE MenuItem SET PriceCents = 1.25 WHERE ItemID = 1')

    def test_duplicate_order_item(self):
        self.rejected('INSERT INTO OrderItem VALUES (1, 11, 1, 100)')

    def test_shift_overlap_insert_and_update(self):
        self.rejected("INSERT INTO Shift VALUES (99, 1, 1, '2026-11-20 12:00:00', '2026-11-20 14:00:00')")
        self.rejected("UPDATE Shift SET StartAt='2026-11-20 12:00:00' WHERE ShiftID = 9")

    def test_reservation_overlap_insert_and_update(self):
        with self.assertRaisesRegex(sqlite3.IntegrityError, 'Overlapping reservation'):
            reserve(self.db, 1, 2, '2026-11-20 19:00:00', '2026-11-20 21:00:00', 2)
        self.rejected("UPDATE Reservation SET StartAt='2026-11-20 19:00:00' WHERE ReservationID = 4")

    def test_adjacent_reservations(self):
        new_id = reserve(self.db, 1, 2, '2026-11-20 16:00:00', '2026-11-20 18:00:00', 2)
        self.assertIsInstance(new_id, int)

    def test_reservation_capacity(self):
        with self.assertRaisesRegex(sqlite3.IntegrityError, 'capacity'):
            reserve(self.db, 1, 1, '2026-11-22 12:00:00', '2026-11-22 14:00:00', 3)
        self.rejected('UPDATE Reservation SET PartySize = 20 WHERE ReservationID = 1')
        self.rejected('UPDATE DiningTable SET Seats = 1 WHERE TableID = 2')

    def test_cancelled_reservation_and_availability(self):
        result = available_tables(self.db, 1, '2026-11-20 18:00:00', '2026-11-20 20:00:00', 4)
        self.assertEqual([r['TableID'] for r in result], [4])
        reserve(self.db, 1, 4, '2026-11-20 18:00:00', '2026-11-20 20:00:00', 4)
        self.rejected("UPDATE Reservation SET Status='confirmed' WHERE ReservationID=5")

    def test_order_shift_and_branch(self):
        for table, at in [(1,'2026-11-20 23:00:00'),(6,'2026-11-20 12:00:00'),(1,'2026-11-20 22:00:00')]:
            with self.assertRaisesRegex(sqlite3.IntegrityError, 'outside shift'):
                add_order(self.db, table, 1, at, [(11,1)])
        self.rejected('UPDATE SalesOrder SET TableID=6 WHERE OrderID=1')

    def test_parent_updates(self):
        self.rejected("UPDATE Shift SET EndAt='2026-11-20 10:30:00' WHERE ShiftID=1")
        self.rejected('UPDATE Employee SET RestaurantID=2 WHERE EmployeeID=1')
        self.rejected('UPDATE DiningTable SET RestaurantID=2 WHERE TableID=1')

    def test_order_transaction_rollback(self):
        before = self.db.execute('SELECT COUNT(*) FROM SalesOrder').fetchone()[0]
        with self.assertRaises(ValueError):
            add_order(self.db, 1, 1, '2026-11-20 12:00:00', [(11,1),(999,1)])
        self.assertEqual(self.db.execute('SELECT COUNT(*) FROM SalesOrder').fetchone()[0], before)
        self.assertFalse(self.db.in_transaction)

    def test_unavailable_and_duplicate_items(self):
        for items in [[(50,1)],[(11,0)],[(11,1),(11,2)]]:
            with self.assertRaises(ValueError): add_order(self.db,1,1,'2026-11-20 12:00:00',items)

    def test_price_history_and_new_order(self):
        before = self.db.execute('SELECT TotalCents FROM OrderSummary WHERE OrderID=1').fetchone()[0]
        with self.db: self.db.execute('UPDATE MenuItem SET PriceCents=9900 WHERE ItemID=11')
        self.assertEqual(self.db.execute('SELECT TotalCents FROM OrderSummary WHERE OrderID=1').fetchone()[0], before)
        oid = add_order(self.db, 1, 1, '2026-11-20 12:00:00', [(11,2)])
        self.assertEqual(self.db.execute('SELECT TotalCents FROM OrderSummary WHERE OrderID=?',(oid,)).fetchone()[0],19800)

    def test_paid_revenue_independently(self):
        expected = sum(q*p for q,p in self.db.execute('''SELECT oi.Quantity, oi.UnitPriceCents FROM OrderItem oi
            JOIN SalesOrder o ON o.OrderID=oi.OrderID WHERE o.Status='paid' '''))
        self.assertEqual(self.db.execute("SELECT SUM(TotalCents) FROM OrderSummary WHERE Status='paid'").fetchone()[0],expected)
        self.assertEqual(self.db.execute("SELECT COUNT(*) FROM OrderSummary WHERE Status='paid'").fetchone()[0],23)

    def test_readonly_connection(self):
        ro = connect(self.path, readonly=True)
        try:
            with self.assertRaises(sqlite3.OperationalError): ro.execute('DELETE FROM MenuItem')
        finally: ro.close()

    def test_all_queries(self):
        statements = (ROOT/'sql/03_queries.sql').read_text().split(';')
        resultsets = [self.db.execute(s).fetchall() for s in statements if s.strip()]
        self.assertEqual(len(resultsets),11)
        self.assertTrue(all(resultsets))

    def test_rebuild_does_not_overwrite(self):
        before = self.path.read_bytes()
        with self.assertRaises(FileExistsError): build(self.path)
        self.assertEqual(self.path.read_bytes(),before)

    def test_input_time_validation(self):
        with self.assertRaises(ValueError): reserve(self.db,1,2,'2026-02-30 12:00:00','2026-02-30 14:00:00',2)
        self.rejected("UPDATE Reservation SET EndAt=StartAt WHERE ReservationID=1")
        self.rejected("UPDATE Shift SET StartAt='invalid' WHERE ShiftID=1")

if __name__ == '__main__': unittest.main(verbosity=2)
