"""toko-umkm (kit pengganti buatan kelompok): API toko sederhana untuk uji flash sale.
Endpoint:  GET /            -> status
           GET /produk/<id> -> {id, nama, stok, pesanan}
           POST /checkout   -> {"produk":"P999","qty":1}  200 ok | 409 habis
CHECKOUT_MODE=atomic (aman) | naive (baca-lalu-tulis, rawan overselling; untuk baseline)."""
import os, time, threading
from urllib.parse import urlparse
import psycopg2
from psycopg2.pool import ThreadedConnectionPool
from flask import Flask, jsonify, request

MODE = os.environ.get("CHECKOUT_MODE", "atomic")
url = urlparse(os.environ.get("DATABASE_URL", "postgresql://toko:toko123@db:5432/toko"))
pw_file = os.environ.get("DB_PASSWORD_FILE")
password = open(pw_file).read().strip() if pw_file and os.path.exists(pw_file) else url.password
DSN = dict(host=url.hostname, port=url.port or 5432, user=url.username, password=password, dbname=url.path.lstrip("/"))
POOL_MAX = int(os.environ.get("DB_POOL_MAX", "8"))
pool = None
_lock = threading.Lock()

def get_pool():
    global pool
    with _lock:
        if pool is None:
            for _ in range(60):                       # tunggu DB siap
                try:
                    p = ThreadedConnectionPool(1, POOL_MAX, **DSN); break
                except psycopg2.OperationalError:
                    time.sleep(1)
            else:
                raise RuntimeError("DB tidak siap")
            c = p.getconn()
            try:
                with c, c.cursor() as cur:
                    cur.execute("SELECT pg_advisory_xact_lock(42)")
                    cur.execute("""CREATE TABLE IF NOT EXISTS produk(id text PRIMARY KEY, nama text, stok int NOT NULL)""")
                    cur.execute("""CREATE TABLE IF NOT EXISTS pesanan(id serial PRIMARY KEY, produk_id text, qty int, waktu timestamptz DEFAULT now())""")
                    cur.execute("""INSERT INTO produk VALUES('P999','Produk Flash Sale',20) ON CONFLICT DO NOTHING""")
            finally:
                p.putconn(c)
            pool = p
    return pool

app = Flask(__name__)

@app.get("/")
def root():
    return jsonify(status="ok", mode=MODE)

@app.get("/produk/<pid>")
def produk(pid):
    p = get_pool(); c = p.getconn()
    try:
        with c, c.cursor() as cur:
            cur.execute("SELECT id,nama,stok FROM produk WHERE id=%s", (pid,)); r = cur.fetchone()
            cur.execute("SELECT count(*) FROM pesanan WHERE produk_id=%s", (pid,)); n = cur.fetchone()[0]
        if not r: return jsonify(error="tidak ada"), 404
        return jsonify(id=r[0], nama=r[1], stok=r[2], pesanan=n)
    finally:
        p.putconn(c)

@app.post("/checkout")
def checkout():
    d = request.get_json(silent=True) or {}
    pid, qty = d.get("produk", "P999"), int(d.get("qty", 1))
    p = get_pool(); c = p.getconn()
    try:
        with c, c.cursor() as cur:
            if MODE == "naive":                        # baca-lalu-tulis: ada jeda antara cek dan tulis
                cur.execute("SELECT stok FROM produk WHERE id=%s", (pid,)); row = cur.fetchone()
                if not row or row[0] < qty:
                    return jsonify(status="habis"), 409
                time.sleep(0.005)                      # simulasi pemrosesan (memperlebar jendela race)
                cur.execute("UPDATE produk SET stok=stok-%s WHERE id=%s", (qty, pid))
            else:                                      # atomik: cek dan kurangi dalam satu perintah
                cur.execute("UPDATE produk SET stok=stok-%s WHERE id=%s AND stok>=%s RETURNING stok", (qty, pid, qty))
                if cur.fetchone() is None:
                    return jsonify(status="habis"), 409
            cur.execute("INSERT INTO pesanan(produk_id,qty) VALUES(%s,%s)", (pid, qty))
        return jsonify(status="ok")
    finally:
        p.putconn(c)
