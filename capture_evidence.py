"""Capture real query results and application output without changing the seed DB."""
import csv
import json
import platform
import sqlite3
import subprocess
import sys
from pathlib import Path
from app import connect

ROOT = Path(__file__).resolve().parent

def main():
    out = ROOT / 'evidence'; out.mkdir(exist_ok=True)
    db = connect(ROOT/'restaurant.db', readonly=True)
    try:
        tables = [r[0] for r in db.execute("SELECT name FROM sqlite_master WHERE type='table' ORDER BY name")]
        counts = [(t, db.execute(f'SELECT COUNT(*) FROM {t}').fetchone()[0]) for t in tables]
        with (out/'table_counts.csv').open('w',newline='',encoding='utf-8') as f:
            w=csv.writer(f);w.writerow(['TableName','RowCount']);w.writerows(counts)
        queries = [s.strip() for s in (ROOT/'sql/03_queries.sql').read_text().split(';') if s.strip()]
        results = []
        for i,q in enumerate(queries,1):
            cur=db.execute(q); columns=[d[0] for d in cur.description]; rows=[list(r) for r in cur.fetchall()]
            with (out/f'Q{i:02d}.csv').open('w',newline='',encoding='utf-8') as f:
                w=csv.writer(f);w.writerow(columns);w.writerows(rows)
            results.append({'query':f'Q{i:02d}','columns':columns,'rows':rows})
        (out/'query_results.json').write_text(json.dumps(results,indent=2,ensure_ascii=False),encoding='utf-8')
        verification={'python_version':platform.python_version(),'sqlite_version':sqlite3.sqlite_version,
            'integrity_check':db.execute('PRAGMA integrity_check').fetchone()[0],
            'foreign_key_check':[list(r) for r in db.execute('PRAGMA foreign_key_check')],
            'table_counts':dict(counts)}
    finally: db.close()
    commands=[['sales','--date','2026-11-20'],['shifts','--date','2026-11-20'],
        ['availability','--branch','1','--start','2026-11-20 18:00:00','--end','2026-11-20 20:00:00','--party','4']]
    transcript=[]
    for args in commands:
        result=subprocess.run([sys.executable,str(ROOT/'app.py'),*args],capture_output=True,text=True,check=True)
        transcript.append('python app.py '+ ' '.join('"'+a+'"' if ' ' in a else a for a in args)+'\n'+result.stdout)
    (out/'application_output.txt').write_text('\n'.join(transcript),encoding='utf-8')
    tests=subprocess.run([sys.executable,'-m','unittest','-v','test_project'],cwd=ROOT,capture_output=True,text=True)
    (out/'test_results.txt').write_text(tests.stdout+tests.stderr,encoding='utf-8')
    verification['tests_exit_code']=tests.returncode
    (out/'verification.json').write_text(json.dumps(verification,indent=2),encoding='utf-8')
    if tests.returncode: raise SystemExit(tests.returncode)
    print('Captured 11 query result sets, row counts, CLI output and passing test log.')

if __name__ == '__main__': main()
