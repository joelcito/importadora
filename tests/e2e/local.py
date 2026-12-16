"""Sirve la compilación Quasar y enruta la API a SQLite temporal con Playwright."""
import os
import sys
from pathlib import Path
from threading import Thread
from http.server import ThreadingHTTPServer, SimpleHTTPRequestHandler
from functools import partial

root = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(root))
from features.environment import ScenarioServer
from panel import run

handler = partial(SimpleHTTPRequestHandler, directory=str(root / "frontend-app/dist/spa"))
with ScenarioServer() as env, ThreadingHTTPServer(("127.0.0.1", 0), handler) as server:
    os.environ.update(ADMIN_EMAIL=env["IMPORTADORA_BDD_EMAIL"], ADMIN_PASSWORD=env["IMPORTADORA_BDD_PASSWORD"],
                      PANEL_URL=f"http://127.0.0.1:{server.server_port}")
    Thread(target=server.serve_forever, daemon=True).start()
    try:
        run(env["IMPORTADORA_BDD_URL"])
    finally:
        server.shutdown()
