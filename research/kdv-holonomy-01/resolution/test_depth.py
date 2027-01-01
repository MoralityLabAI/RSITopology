"""Check all archived Bezout identities. Rebuild representative extremizers."""
import json
import sympy as S
from audit import ROOT, h, x, check_branch, predict


def test_physical_bounds():
    archive = json.loads((ROOT.parent/"newton"/"predictions.json").read_text("utf8"))["cases"]
    saved = json.loads((ROOT/"depth.json").read_text("utf8"))["paths"]
    assert len(archive) == len(saved) == 10
    for key,row in archive.items():
        assert [check_branch(row, t) for t in row["tree"]["children"]] == saved[key]
    deep, = saved["nested_17_8"]
    assert (deep["depth"],deep["B"],deep["bound"]) == (9,116,921)


def test_equality_and_primitive_denominators():
    saved = json.loads((ROOT/"depth.json").read_text("utf8"))["sharp"]
    assert {(v["multiplicity"], v["B"]) for v in saved} == {
        (d,B) for d in range(1,7) for B in (1,2,3,5)}
    for v in saved:
        d,B = v["multiplicity"], v["B"]
        assert v["depth"] == v["bound"] == 1+d*(B-1)
        assert v["nodes"] == 1+d*d*(B-1)
        if (d,B) in ((1,5), (4,1), (3,3)):
            row = predict(x**d - h*(1+x)**d, h**B)
            top, = row["tree"]["children"]
            assert check_branch(row,top) == v
            assert S.Rational(top["level"]) == S.Rational(1,d)
            if B > 1:
                active = top["children"]
                for i in range(2, v["depth"]+1):
                    assert sum(n["copies"] for n in active) == d
                    assert all(S.Rational(n["level"]) == S.Rational(i,d) for n in active)
                    assert all(n["flux"] == int(i==v["depth"]) for n in active)
                    active = [c for n in active for c in n["children"]]
                assert active == []


def test_zero_center_and_reciprocal():
    # The zero center may have fractional radius while its center lattice
    # stays unchanged. The reversal makes the same issue appear at infinity.
    for p,q in [(x**5+h*x**2,h**4), (1+h*x**3,h**4*x**5)]:
        row = predict(p,q)
        top, = row["tree"]["children"]
        assert top["level"] == "1/3"
        assert any(n["incoming"] == 2 and not n["center"] for n in top["children"])
        b = check_branch(row, top)
        assert b["depth"] <= b["bound"]
def test_nested_logarithmic_cuts():
    from necks import trial
    cases = json.loads((ROOT.parent/"newton"/"predictions.json").read_text())["cases"]
    receipt = json.loads((ROOT/"necks.json").read_text())
    assert set(receipt) == {"six","nested_17_8"}
    for name, series in receipt.items():
        row = cases[name]
        assert [r["k"] for r in series] == [128,192,256,384]
        assert all(r["edges"] == (8 if name == "six" else 29) for r in series)
        last = 1
        for r in series:
            assert r["precision_gap"] < 1e-10 and r["min_gap_mass"] > -1e-13
            assert r["absolute_gap_sum"] < last
            assert abs(r["signed_gap_sum"]+r["captured"]-row["degree"]) < 1e-13
            last = r["absolute_gap_sum"]
        new = trial(row,128,series[0]["log_power"],32)
        for field in ("max_core_error","absolute_gap_sum","captured"):
            assert abs(new[field]-series[0][field]) < 1e-12
