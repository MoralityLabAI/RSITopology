import json
from fractions import Fraction
import numpy as np
import pytest
from mpmath import mp
from transport import Circle, distance, fine, phase, lineage, realify, reference
from experiment import CASES, OUT, controls, precision_null, PIN
from continuation import wave_tests
from exact import verify
from certify import certify


def receipt(name):
    return json.loads((OUT/(name+".json")).read_text(encoding="utf8"))


def test_formal_rational_identities():
    assert verify() == receipt("exact")


def test_continuation():
    r = wave_tests()
    assert max(a["scaled"] for a in r["pde"]) < 1e-50
    assert [a["permutation"] for a in r["sheets"]] == [[1,0],[1,2,0]]
    for row in r["integrals"]:
        assert row["error"] < max(1e-8,5*row["tol"])
    assert r["integrals"][0]["identity_distance"] > 1


def test_matched_gauge_and_controls():
    r = controls()
    for key in ("matched_retention_error","orthogonal_gauge_error","reversal_error"):
        assert r[key] < 1e-12
    assert r["periodic_random_gauge_chord"]["polar"] < 1e-12
    assert r["circle"]["loss"] > .68
    assert abs(r["constant_plane"]["loss"]) < 1e-12
    assert abs(r["retrace"]["loss"]) < 1e-12
    a = r["two_cycles"]
    assert a["ordered_retention_delta"] < 1e-12
    assert a["once"]["loss"]-a["twice"]["loss"] > .5
    assert r["missing_rank"]["status"]=="rank_or_ambient_mismatch"
    assert r["collapsed"]["status"]=="unsupported"
    assert r["undersampled"]["status"]=="broken_cycle"


def test_refuse_missing_or_invalid():
    for data in [[],np.zeros((5,4,2)),np.full((4,4,1),np.nan),np.zeros((5,1,2))]:
        assert "H" not in lineage(data)
    with pytest.raises(ValueError):
        Circle("stationary",center="1",radius="1").frames(64)
    with pytest.raises(ValueError):
        lineage(np.ones((3,4,1)), floor=0)


def test_circular_product():
    for N in (16,64,256):
        m = .8+.2*np.exp(-2j*np.pi/N)
        c = CASES["centered_pole"]
        h = phase(c.frames(N),"polar")
        assert abs(np.exp(1j*h)-(m/abs(m))**N) < 1e-12
        assert distance(h,float(fine(c,N,35,True))) < 1e-13
        assert distance(h,c.stationary_phase())*N**2 < 4.1


def test_rational_certificates():
    with mp.workdps(50):
        for row in receipt("bounds"):
            N = row["N"]
            assert certify(N)==row
            m = (4+mp.expjpi(mp.mpf(-2)/N))/5
            H = (m/abs(m))**N
            assert abs(m)**2 > mp.mpf(row["retention_lower"])
            assert abs(H-mp.expjpi(mp.mpf(-2)/5)) < mp.mpf(row["chord_error_upper"])
            assert abs(H-1) > mp.mpf(row["identity_distance_lower"]) > 0
    with pytest.raises(ArithmeticError):
        certify(4,Fraction(1,5))


@pytest.mark.parametrize("name",CASES)
def test_high_precision_and_convergence(name):
    c = CASES[name]
    truth = float(reference(c)["phase"])
    assert distance(truth,float(receipt("convergence")[name]["truth"]["phase"])) < 1e-14
    if c.family=="stationary":
        assert distance(truth,c.stationary_phase()) < 1e-13
    n = c.frames(2048)
    assert distance(phase(n,"fourier"),truth) < 1e-12
    for m in ("centered","polar"):
        e = [distance(phase(n[::k],m),truth) for k in (4,2,1)]
        assert e[-1]<5e-6
        assert 3.8 < e[0]/e[1] < 4.2
    complex_line = lineage(n[:,:,None])
    real_plane = lineage(realify(n))
    assert abs(complex_line["loss"]-real_plane["loss"]) < 1e-10


def test_false_positive_and_stability():
    data = precision_null()
    assert data["unprotected"][0]["spurious_chord"] > .01
    assert data["unprotected"][-1]["spurious_chord"] < 1e-40
    c = Circle("kp","1e-8",ell="1e-8")
    with mp.workdps(50):
        assert abs(mp.mpf(reference(c)["phase"])-mp.mpf(data["adaptive_reference"]["phase"]))<1e-25


def test_pinned_receipt():
    data = receipt("pinned")
    assert data["commit"]==PIN
    pair = data["matched"]
    assert pair["max_ordered_retention_delta"] < 1e-12
    one,two = pair["arms"]
    assert one["beta_1"]==two["beta_1"]==1
    assert one["canonical_degrees"]-two["canonical_degrees"]>35
    rows = data["comparisons"]
    assert len(rows)==2*len(CASES)
    for key,row in rows.items():
        name,n = key.split("/")
        local = lineage(realify(CASES[name].frames(int(n))))
        assert local["status"]==row["local"]
        assert (local["status"]=="admitted") == bool(row["beta_1"])
        if row["beta_1"]:
            assert row["matrix_error"] < 1e-10
            assert abs(np.degrees(max(local["eigenphases"]))-row["canonical_degrees"][0]) < 1e-8
