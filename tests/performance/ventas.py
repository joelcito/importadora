"""Carga de ventas sobre una base efímera. Ejecutar desde la raíz."""
import json
import os
import sys
import time
from concurrent.futures import ThreadPoolExecutor
from http.cookiejar import CookieJar
from pathlib import Path
from urllib.request import build_opener, HTTPCookieProcessor, ProxyHandler, Request

sys.path.insert(0, str(Path(__file__).resolve().parents[2]))
from features.environment import ScenarioServer


def client():
    browser = build_opener(ProxyHandler({}), HTTPCookieProcessor(CookieJar()))
    headers = {"Accept": "application/json", "Content-Type": "application/json"}

    def call(path, data=None):
        body = json.dumps(data).encode() if data is not None else None
        with browser.open(Request(base + path, body, headers), timeout=10) as response:
            return json.load(response)

    headers["X-CSRF-TOKEN"] = call("csrf")["token"]
    call("login", {"email": env["IMPORTADORA_BDD_EMAIL"], "password": env["IMPORTADORA_BDD_PASSWORD"]})
    headers["X-CSRF-TOKEN"] = call("csrf")["token"]
    return call


def sell(call):
    times = []
    for _ in range(10):
        start = time.perf_counter()
        result = call("sales", {"lines": [{"product_id": product, "quantity": 1}]})
        times.append((time.perf_counter() - start) * 1000)
        if result["data"]["total_cents"] != 100:
            raise ValueError("Total incorrecto")
    return times


if sys.platform == "win32":
    os.environ.setdefault("IMPORTADORA_BDD_FLAGS", "-dzend_extension=opcache -dopcache.enable_cli=1")
with ScenarioServer() as env:
    base = env["IMPORTADORA_BDD_URL"] + "/api/v1/"
    clients = [client() for _ in range(4)]
    product = clients[0]("products", {"sku": "LOAD", "name": "Carga", "price_cents": 100, "minimum_stock": 0})["data"]["id"]
    clients[0]("stock-entries", {"product_id": product, "quantity": 40})
    with ThreadPoolExecutor(4) as pool:
        samples = sorted(t for group in pool.map(sell, clients) for t in group)
    p95 = samples[37]
    print(f"40 ventas, 4 sesiones, p95 = {p95:.2f} ms")
    if p95 >= 500:
        sys.exit("p95 fuera del umbral")
