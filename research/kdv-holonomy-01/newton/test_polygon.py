import json
import sympy as S
import pytest
from polygon import x, h, predict, spectrum, walk
from predict import experiments, ROOT


def test_predicted_spectra():
    data = experiments()
    assert data == json.loads((ROOT/"predictions.json").read_text())
    cases = data["cases"]
    assert cases["six"]["spectrum"] == {"0":[1], "3/2":[2], "2":[1]*6}
    assert cases["cubic"]["spectrum"] == {"0":[1], "2":[1]*3}
    assert cases["axial"]["spectrum"] == {"3/4":[4]}
    assert cases["nested_17_8"]["spectrum"] == {"17/24":[3], "11/8":[1], "17/8":[1]*4}
    for power, inner in (("9_4","9/4"), ("5_2","5/2"), ("3","3"), ("4","4")):
        row = cases["nested_"+power]
        assert row["spectrum"] == {"3/4":[4], inner:[1]*4}
    for row in cases.values():
        assert sum(sum(v) for v in row["spectrum"].values()) == row["degree"]
        for _, node, parent in walk(row["tree"]):
            if parent:
                m = node["incoming"]
                lam = S.Rational(node["level"])-S.Rational(parent["level"])
                weights = {int(j): S.Rational(v)+int(j)*lam for j, v in node["joint_orders"].items()}
                assert min(weights.values()) == weights[m] == lam*m
                assert any(j < m and v == lam*m for j, v in weights.items())


def test_identical_support_different_concentration():
    rows = experiments()["cases"]
    def support(row):
        return [S.Poly(v, x, h).monoms() for v in [row["F"], row["G"], *row["pair"]]]
    assert support(rows["double"]) == support(rows["simple"])
    assert rows["double"]["spectrum"] == {"0":[1], "3/2":[2]*3}
    assert rows["simple"]["spectrum"] == {"0":[1], "2":[1]*6}


def test_cancellation_base_change_and_infinity():
    P, Q = x**2+h, x**2-h
    ref = predict(P, Q)
    assert spectrum(ref) == {"1/2":[2]}
    assert predict(P*x*h, Q*x*h)["tree"] == ref["tree"]
    assert spectrum(predict(P+Q, P-3*Q)) == spectrum(ref)
    assert spectrum(predict(P.subs(h,h**3), Q.subs(h,h**3), 3)) == spectrum(ref)
    inv = predict(h*x**2, 1)
    assert inv["tree"]["children"][0]["chart"] == "1/x"
    assert spectrum(inv) == {"1/2":[2]}
    assert spectrum(predict(x, h*x**2+1)) == {"0":[1], "1":[1]}
    assert spectrum(predict(x, 0)) == {}
    with pytest.raises(ValueError):
        predict(0, 0)
