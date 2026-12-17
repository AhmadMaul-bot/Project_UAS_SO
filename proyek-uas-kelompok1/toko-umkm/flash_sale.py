#!/usr/bin/env python3
"""Simulasi flash sale: N pembeli bersamaan membeli P999 (stok 20). Hanya pustaka standar.
Pakai: python3 flash_sale.py [--url http://127.0.0.1] [--buyers 500]"""
import argparse, json, threading, time, urllib.request, urllib.error
ap = argparse.ArgumentParser(); ap.add_argument("--url", default="http://127.0.0.1"); ap.add_argument("--buyers", type=int, default=500)
a = ap.parse_args()
res, lock = [], threading.Lock()
def buy():
    req = urllib.request.Request(a.url + "/checkout", data=json.dumps({"produk": "P999", "qty": 1}).encode(), headers={"Content-Type": "application/json"})
    t = time.time()
    try:
        code = urllib.request.urlopen(req, timeout=30).status
    except urllib.error.HTTPError as e: code = e.code
    except Exception: code = 0
    with lock: res.append((code, (time.time() - t) * 1000))
ths = [threading.Thread(target=buy) for _ in range(a.buyers)]
t0 = time.time(); [t.start() for t in ths]; [t.join() for t in ths]; dur = time.time() - t0
lat = sorted(x[1] for x in res); p95 = lat[int(0.95 * len(lat)) - 1]
cnt = {}
for c, _ in res: cnt[c] = cnt.get(c, 0) + 1
info = json.load(urllib.request.urlopen(a.url + "/produk/P999"))
print(f"pembeli={a.buyers} durasi={dur:.2f}s p95={p95:.0f}ms status={cnt}")
print(f"stok_akhir={info['stok']} pesanan_tercatat={info['pesanan']}")
print("HASIL:", "AMAN (tanpa overselling)" if info["stok"] >= 0 and info["pesanan"] <= 20 else "OVERSELLING TERDETEKSI")
