import json
import sympy as S
from families import ROOT, audit, x, degrees, rational_chart


def test_exact_receipt():
    rows = audit()
    assert json.loads(json.dumps(rows)) == json.loads((ROOT/"families.json").read_text())
    assert len(rows)==20
    for k,row in rows.items():
        if k.startswith("kdv"):
            n = int(k[3:])
            assert row["degree"]==n**2
            assert max(row["distinct_by_order"])<=2
            if n%3==0:
                assert row["distinct_by_order"][2]>=1
        if k.startswith("exp"):
            m = int(k[3:])
            assert row["distinct_by_order"]=={1:m-1,m-1:1}
    assert rows["kp4"]["distinct_by_order"]=={2:3}
    assert rows["kp4_oblique"]["distinct_by_order"]=={1:6}
    assert rows["kp4_partner"]["infinity_order"]==4
    assert rows["kp4"]["F"]==rows["kp4_partner"]["F"]


def test_reduce_before_counting():
    f = x**4+2*x
    g = f-x*S.diff(f,x)
    N,D = rational_chart(f,g)
    assert S.cancel(N/D-6/(x*(x**3+2)))==0
    assert degrees(N,D)==({},4,4)
    N,D = rational_chart(x**6-5*x**3-5,x**3-1)
    assert degrees(N,D)==({1:6,2:1},1,9)
    assert S.limit(N/(D*x**2),x,0)==-6
