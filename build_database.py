"""Build a fresh demo database; refuse to overwrite any existing file."""
import argparse
import sqlite3
from pathlib import Path

ROOT = Path(__file__).resolve().parent

def build(destination):
    destination = Path(destination)
    # Exclusive file creation prevents an accidental overwrite.
    with destination.open('xb'):
        pass
    db = sqlite3.connect(destination)
    try:
        db.execute('PRAGMA foreign_keys = ON')
        for filename in ['01_schema.sql', '02_seed.sql']:
            db.executescript((ROOT / 'sql' / filename).read_text(encoding='utf-8'))
        assert db.execute('PRAGMA integrity_check').fetchone()[0] == 'ok'
        assert not db.execute('PRAGMA foreign_key_check').fetchall()
    except Exception:
        db.close(); destination.unlink(); raise
    finally:
        db.close()
    print(f'Created {destination.resolve()}')

if __name__ == '__main__':
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--db', type=Path, default=ROOT / 'restaurant.db')
    args = p.parse_args()
    try: build(args.db)
    except FileExistsError: p.exit(1, 'File already exists. Choose a new --db path.\n')
