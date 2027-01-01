import json
import numpy as np
from collision import algebra, zoom, direct
from experiment import OUT, PIN
from transport import phase, distance, lineage, realify


def test_degree_drop_and_zoom():
    data = json.loads((OUT/"collision.json").read_text())
    for m in (2,3):
        exact = algebra(m)
        assert exact==data["exact"][str(m)]
        assert exact["degree"]-exact["collision_degree"]==m
        for j in range(m):
            for exponent in (1,3,12):
                n = zoom(m,j,10.**(-exponent),512)
                theta,clearance = direct(m,j,exponent,128,65)
                assert clearance>0
                assert distance(phase(n,"fourier"),float(theta)) < 1e-12
                assert distance(phase(n,"polar"),float(theta)) < 1.65e-5
                assert lineage(realify(n))["retention"]>.99996
                assert distance(float(theta),-2*np.pi/5) < 1.1*10**(-2*exponent)+1e-15
    for case,rows in data["pole_circles"].items():
        assert abs(float(rows["12"]["phase"])) < 1e-24
    assert len(data["rows"])==30
    pin = json.loads((OUT/"zoom_pinned.json").read_text())
    assert pin["pin"]==PIN and len(pin["rows"])==30
    assert all(r["beta_1"]==1 and r["error"]<1e-10 for r in pin["rows"])
