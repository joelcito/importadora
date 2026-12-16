"""Ejecutar desde la raíz. Cada evaluación inicia una sesión aislada."""
import argparse
import json
import re
import subprocess
import tempfile
from pathlib import Path

roles = ["desarrollador", "pruebas", "seguridad", "calidad", "documentacion"]
parser = argparse.ArgumentParser()
parser.add_argument("historia", choices=[f"HU-{n:02}" for n in range(1, 28)])
parser.add_argument("rol", choices=roles)
args = parser.parse_args()
sha = subprocess.check_output(["git", "rev-parse", "HEAD"], text=True).strip()
if subprocess.check_output(["git", "status", "--porcelain", "--untracked-files=no"]):
    raise SystemExit("Guarda primero el cambio en una rama.")
if subprocess.check_output(["git", "branch", "--show-current"], text=True).strip() in ("", "main"):
    raise SystemExit("Trabaja sobre una rama de historia.")
folder = Path("evidencia") / args.historia / sha
folder.mkdir(parents=True, exist_ok=True)
index = roles.index(args.rol)
for role in roles[:index]:
    previous = json.loads((folder / f"{role}.json").read_text(encoding="utf8"))
    if previous["decision"] != "continuar":
        raise SystemExit(f"Bloqueado por {role}")
target = folder / f"{args.rol}.json"
if target.exists():
    raise SystemExit("Revisión ya registrada. Conserva el historial.")
prompt = Path("agents", args.rol, "prompt.md").read_text(encoding="utf8")
prompt += f"\nHistoria {args.historia}, commit {sha}. Revisa git show HEAD y registros en {folder}."
prompt += ' Devuelve SOLO JSON con decision (continuar o rechazar), motivo y evidencia como textos.'
with tempfile.TemporaryDirectory() as temp:
    result = Path(temp) / "result"
    subprocess.run(["codex", "exec", "--ephemeral", "--sandbox", "read-only",
                    "--output-last-message", str(result), "-"], input=prompt,
                   text=True, encoding="utf8", check=True)
    data = json.loads(result.read_text(encoding="utf8"))
if data.get("decision") not in ("continuar", "rechazar") or not all(
    isinstance(data.get(key), str) and data[key].strip() for key in ("motivo", "evidencia")
):
    raise SystemExit("Informe inválido")
report = {key: data[key] for key in ("decision", "motivo", "evidencia")}
if re.search(r"(?i)(bearer\s+|password\s*[:=]|APP_KEY=|[\w.-]+@[\w.-]+\.)", str(report)):
    raise SystemExit("Posibles datos sensibles. Revisa la sesión.")
report.update(rol=args.rol, historia=args.historia, commit=sha)
with target.open("x", encoding="utf8") as out:
    json.dump(report, out, indent=2, ensure_ascii=False)
print(target, report["decision"])
raise SystemExit(int(report["decision"] == "rechazar"))
