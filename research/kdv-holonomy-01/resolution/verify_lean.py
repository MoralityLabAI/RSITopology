"""Compile into a fresh module directory and check named theorems in the kernel."""
from pathlib import Path
import argparse
import hashlib
import os
import re
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent
SRC = ROOT.parent
MODULES = ("Hierarchy","Resolution","Descent","Visibility","Sharp","NoEscape","Certification","Compactification")
LEAN = os.environ.get("LEAN_EXE", "lean")


def theorem_names(path):
    stack = []
    for line in path.read_text("utf8").splitlines():
        for cmd in ("namespace","end","theorem"):
            if line.startswith(cmd+" "):
                name = line.split()[1]
                if cmd == "namespace":
                    stack.append(name)
                elif cmd == "end":
                    if stack.pop() != name:
                        raise ValueError(line)
                else:
                    yield ".".join([*stack, name])
    if stack:
        raise ValueError(stack)


def digest(p):
    return hashlib.sha256(p.read_text(encoding="utf8").encode()).hexdigest()


def audit(single=False):
    with tempfile.TemporaryDirectory(prefix="kdv04-") as temp:
        out = Path(temp)
        env = os.environ.copy()
        env["LEAN_PATH"] = os.pathsep.join(filter(None,[str(out),env.get("LEAN_PATH")]))
        def run(*args):
            result = subprocess.run([LEAN,"-j1",*args],env=env,cwd=SRC,encoding="utf8",
                                    stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
            if result.returncode or re.search(r"warning:|error:|sorryAx",result.stdout):
                raise RuntimeError(f"Lean exited with {result.returncode}\n{result.stdout}")
            return result.stdout.strip()
        lines = [run("--version"),"Single compilation unit" if single else "Separate modules"]
        imports, bodies = [], []
        names = []
        for module in MODULES:
            path = SRC/(module+".lean")
            fingerprint = digest(path)
            if single:
                # Preserve the module boundaries for all scoped options and opens.
                body = []
                for line in path.read_text("utf8").splitlines():
                    if line.startswith("import "):
                        if line[7:] not in MODULES and line not in imports:
                            imports.append(line)
                    else:
                        body.append(line)
                if body.count("noncomputable section") != 1:
                    raise ValueError("unexpected section layout")
                bodies.extend(["section",*body,"end","end"])
            else:
                run("-R",str(SRC),"-o",str(out/(module+".olean")),path.name)
            if digest(path) != fingerprint:
                raise RuntimeError("source changed during build")
            lines.append(f"{path.name}  {fingerprint}")
            if module != "Hierarchy":
                names.extend(theorem_names(path))
            if not single:
                print(module, "checked", flush=True)
        checks = out/"KernelAudit.lean"
        if not single:
            imports = ["import "+m for m in MODULES]
        checks.write_text("\n".join([*imports,*bodies,*("#print axioms "+n for n in names)])+"\n",
                          encoding="utf8")
        receipt = run("-R",str(out),str(checks))
        standard = {"propext", "Classical.choice", "Quot.sound"}
        for n in names:
            match = re.search("'"+re.escape(n)+r"' depends on axioms:\s*\[([^\]]*)\]", receipt)
            if match is None or not set(match[1].split(", ")) <= standard:
                if "'"+n+"' does not depend on any axioms" not in receipt:
                    raise RuntimeError((n,receipt))
        lines.extend([f"{len(names)} new theorems checked",receipt])
        (ROOT/"lean.txt").write_text("\n".join(lines)+"\n",encoding="utf8")
        print(len(names),"theorems audited")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--single",action="store_true",help="load Mathlib only once")
    audit(parser.parse_args().single)
