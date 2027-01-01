import json
from math import pi
import numpy as np
from mpmath import mp
from measure import ROOT, run
from unfold import unfolding
from transport import distance


def test_mass_radii():
    measured = run()
    recorded = json.loads((ROOT/"radii.json").read_text())
    assert len(measured)==len(recorded)==9
    assert sum(len(l["rows"]) for l in measured)==79
    assert sum(len(l["rejected_brackets"]) for l in measured)==2
    for m,known in zip(measured,recorded,strict=True):
        assert m["label"]==known["label"]
        assert abs(m["slope"]-m["scale_exponent"])<5e-8
        for r,a in zip(m["rows"],known["rows"],strict=True):
            assert r["log10_s"]==a["log10_s"]
            assert abs(r["physical_radius"]/a["physical_radius"]-1)<1e-10
            assert r["mesh_delta"]<1e-10
            assert r["retention"]>.99
            assert max(r[k] for k in ("gauge_delta","unitary_delta","reverse_delta")) < 1e-10
            assert abs(r["reference_mass"]-m["order"]/2)<1e-10
            assert abs(np.cos(r["eigenphases"][0])-np.cos(r["polar"]))<1e-10
        assert distance(m["rows"][-1]["polar"],-pi*m["order"]) < 1e-8
    simple,double,_,kp,weighted,partner,field,*_ = measured
    assert simple["case"]==double["case"]==field["case"]
    assert [l["scale_exponent"] for l in (simple,double,field)]==[2,1.5,3]
    assert abs(weighted["fitted_prefactor"]/kp["fitted_prefactor"]-.5) < 1e-9
    assert abs(partner["fitted_prefactor"]-6**.25)<1e-9
    assert mp.mpf(double["rows"][-1]["mass_at_s2"])<mp.mpf("1e-55")
    assert 0 < mp.mpf(measured[-1]["rows"][-1]["mass_at_s2"])<mp.mpf("1e-350")


def test_unfolding_branches():
    data = unfolding()
    recorded = json.loads((ROOT/"unfold.json").read_text())
    assert len(data)==len(recorded)==6
    for d,e in zip(data,recorded,strict=True):
        assert (d["p"],d["branch"])==(e["p"],e["branch"])
        assert abs(d["slope"]-d["predicted"])<6e-6
        assert abs(d["prefactor"]-.25)<.0002
        for r,a in zip(d["rows"],e["rows"],strict=True):
            assert abs(r["physical_radius"]/a["physical_radius"]-1)<1e-10
            assert abs(r["reference_mass"]-.5)<1e-10
