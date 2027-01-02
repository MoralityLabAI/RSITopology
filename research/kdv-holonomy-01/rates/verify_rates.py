"""Rebuild the 08 source closure and reject warnings and unexpected axioms."""
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT.parent/"physical"))
import verify_physical as audit


if __name__ == "__main__":
    audit.ROOT = audit.verify_lean.ROOT = ROOT
    audit.BASE = ("Resolution", "Descent", "Physical", "OrbitDepth", "FixedGap")
    audit.NEW = ("OrbitRate", "RateFan", "SharpRate", "KPResidues")
    audit.verify_lean.MODULES = audit.BASE + audit.NEW
    audit.verify_lean.audit(single="--single" in sys.argv)
    audit.label_counts()
