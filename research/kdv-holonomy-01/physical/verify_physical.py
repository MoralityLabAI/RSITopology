"""Extend the 04 kernel audit to the 05 dependency closure in a fresh directory."""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT.parent/"resolution"))
import verify_lean

BASE = ("Resolution", "Descent", "Sharp")
NEW = ("Physical", "Waves")


def label_counts():
    receipt = ROOT/"lean.txt"
    data = receipt.read_text(encoding="utf8")
    def count(modules):
        total = 0
        for m in modules:
            src = ROOT.parent/(m+".lean")
            if f"{src.name}  {verify_lean.digest(src)}" not in data:
                raise ValueError(f"stale audit for {m}")
            total += len(list(verify_lean.theorem_names(src)))
        return total
    old, new = count(BASE), count(NEW)
    data = data.replace(f"{old+new} new theorems checked",
                        f"{old+new} theorems checked ({new} new, {old} dependencies)")
    receipt.write_text(data, encoding="utf8")


if __name__ == "__main__":
    verify_lean.ROOT = ROOT
    verify_lean.MODULES = BASE + NEW
    verify_lean.audit(single="--single" in sys.argv)
    label_counts()
