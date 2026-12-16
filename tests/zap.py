"""Comprobación pasiva de respuestas públicas sobre el servidor efímero de BDD."""
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from features.environment import ScenarioServer

jar = Path(os.environ["ZAP_JAR"]).resolve(strict=True)
with ScenarioServer() as env, tempfile.TemporaryDirectory() as directory:
    root = Path(directory)
    url = env["IMPORTADORA_BDD_URL"]
    plan = {
        "env": {"contexts": [{"name": "local", "urls": [url]}]},
        "jobs": [
            {"type": "requestor", "requests": [
                {"url": url + path, "method": "GET", "responseCode": status}
                for path, status in [("/up", 200), ("/api/v1/csrf", 200), ("/api/v1/session", 401)]
            ]},
            {"type": "passiveScan-wait"},
            {"type": "report", "parameters": {
                "template": "traditional-json", "reportDir": str(root), "reportFile": "resultado.json"
            }}
        ]
    }
    config = root / "plan.yaml"
    config.write_text(json.dumps(plan), encoding="utf8")
    subprocess.run(["java", "-jar", str(jar), "-dir", str(root / "zap"),
                    "-cmd", "-silent", "-autorun", str(config)], cwd=jar.parent,
                   timeout=180, check=True)
    report = json.loads((root / "resultado.json").read_text(encoding="utf8"))
    alerts = [alert for site in report["site"] for alert in site["alerts"]]
    for alert in alerts:
        print(alert["pluginid"], alert["riskcode"], alert["name"])
    if any(int(alert["riskcode"]) >= 3 for alert in alerts):
        sys.exit("Riesgo alto detectado")
