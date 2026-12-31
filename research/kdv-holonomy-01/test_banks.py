from pathlib import Path
import json
import numpy as np
import pytest
from banks import read_bank, analyze, cross, retain, scores, FILES


def test_blocked_input(tmp_path):
    with pytest.raises(PermissionError):
        read_bank(tmp_path/"sealed","nb43")
    with pytest.raises(KeyError):
        read_bank(tmp_path,"anything_else")
    p = tmp_path/FILES["inky"][0]
    p.parent.mkdir()
    p.write_bytes(b"unexpected")
    with pytest.raises(ValueError,match="digest"):
        read_bank(tmp_path,"inky")


def test_pairing_and_ties():
    a = np.random.default_rng(2).normal(size=(4,20,2))
    b = np.random.default_rng(4).normal(size=(4,20,2))
    M = cross(a,b)
    assert np.allclose(M[3,1],b[1].T@a[3])
    assert np.allclose(retain(M)[0,1],min(1,np.linalg.svd(b[1].T@a[0],compute_uv=False)[1]**2))
    data = scores(np.array([[.5,.5],[1.,0.]]),np.ones((2,2),dtype=bool))
    assert [v[-1] for v in data]==[.5,0.]


def test_admission_branch_and_gauges():
    rng = np.random.default_rng(42)
    b = np.eye(20,2)+.001*rng.normal(size=(24,2,6,20,2))
    r = analyze(b)
    assert r["totals"]["admitted"]==120
    assert r["measures"]["return"]["status"]=="descriptive"
    assert r["max_gauge_error"]<1e-10 and r["max_reverse_error"]<1e-10
    assert r["qr_discrepancy"]<1e-12


def test_dev_receipt():
    r = json.loads((Path(__file__).parent/"receipts"/"banks.json").read_text())
    for k,(_,digest,count,_) in FILES.items():
        assert r[k]["sha256"]==digest
        assert r[k]["totals"]["pairs"]==count*5
        assert r[k]["totals"]["mismatches"]==count*5*(count//2-1)
        assert r[k]["totals"]["admitted"]==0
        assert r[k]["measures"]["return"]["status"]=="unavailable"
        assert r[k]["max_gauge_error"] is None
        assert r[k]["qr_discrepancy"]<1e-12
