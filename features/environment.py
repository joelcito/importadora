"""Run Behave against a fresh, temporary SQLite database for each scenario."""

import os
from pathlib import Path
import secrets
import socket
import subprocess
import tempfile
import time
from urllib.error import URLError


from http.cookiejar import CookieJar
from urllib.request import HTTPCookieProcessor, ProxyHandler, build_opener


ROOT = Path(__file__).resolve().parents[1]
PHP = os.environ.get("IMPORTADORA_BDD_PHP", "php")


class ScenarioServer:
    def __enter__(self):
        self.temp = tempfile.TemporaryDirectory(prefix="importadora-bdd-")
        self.server = None
        try:
            db = Path(self.temp.name, "bdd.sqlite")
            db.touch()
            with socket.socket() as listener:
                listener.bind(("127.0.0.1", 0))
                port = listener.getsockname()[1]
            base = f"http://127.0.0.1:{port}"
            env = {
                **os.environ,
                "APP_ENV": "testing",
                "APP_URL": base,
                "APP_CONFIG_CACHE": str(Path(self.temp.name, "config.php")),
                "DB_URL": "",
                "DB_CONNECTION": "sqlite",
                "DB_DATABASE": str(db),
                "SESSION_DRIVER": "file",
                "CACHE_STORE": "array",
                "BCRYPT_ROUNDS": "4",
                "ADMIN_EMAIL": "bdd-admin@example.test",
                "SIAT_GATEWAY_URL": "",
                "ADMIN_PASSWORD": secrets.token_hex(20),
            }
            subprocess.run(
                [PHP, "artisan", "migrate", "--seed", "--no-interaction", "--quiet"],
                cwd=ROOT, env=env, check=True,
            )
            self.server = subprocess.Popen(
                [PHP, *os.environ.get("IMPORTADORA_BDD_FLAGS", "").split(), "-S", f"127.0.0.1:{port}", str(ROOT / "vendor/laravel/framework/src/Illuminate/Foundation/resources/server.php")],
                cwd=ROOT / "public", env=env, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
            )
            for _ in range(50):
                try:
                    with build_opener(ProxyHandler({})).open(base + "/up", timeout=1):
                        return {
                            "IMPORTADORA_BDD_URL": base,
                            "IMPORTADORA_BDD_EMAIL": env["ADMIN_EMAIL"],
                            "IMPORTADORA_BDD_PASSWORD": env["ADMIN_PASSWORD"],
                        }
                except (URLError, TimeoutError):
                    time.sleep(0.1)
            raise RuntimeError("Laravel no respondió para las pruebas.")
        except BaseException:
            self.__exit__(None, None, None)
            raise

    def __exit__(self, *exc):
        if self.server and self.server.poll() is None:
            self.server.terminate()
            try:
                self.server.wait(timeout=5)
            except subprocess.TimeoutExpired:
                self.server.kill()
                self.server.wait()
        self.temp.cleanup()


def before_scenario(context, scenario):
    context.client = build_opener(ProxyHandler({}), HTTPCookieProcessor(CookieJar()))
    context.ids = {}
    server = ScenarioServer()
    variables = server.__enter__()
    previous = {name: os.environ.get(name) for name in variables}
    os.environ.update(variables)

    def cleanup():
        for name, value in previous.items():
            if value is None:
                os.environ.pop(name, None)
            else:
                os.environ[name] = value
        server.__exit__(None, None, None)

    context.add_cleanup(cleanup)
