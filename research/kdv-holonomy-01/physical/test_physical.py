import json
from fractions import Fraction
import sympy as S
from collisions import ROOT, study, depth, x, h, predict, walk


def test_fixed_waves_and_depth():
    rows = study()
    assert rows == json.loads((ROOT/"collisions.json").read_text("utf8"))
    assert len(rows) == 7
    for wave in rows.values():
        assert len(wave["residuals"]) >= 5 and not any(wave["residuals"].values())
        for row in wave["arcs"].values():
            assert row["old_equality"] == (row["B"] == 1 or
                (row["multiplicity"] == 1 and row["depth"] == row["B"]))
            assert sum(v["copies"]*v["flux"] for _, v, _ in walk(row["tree"])) == row["degree"]

    cubic = rows["kp_cubic"]["arcs"]
    for key, row in cubic.items():
        B = row["B"]
        edges = [n for _,n,_ in walk(row["tree"]["children"][0])]
        assert [int(n["level"]) for n in edges] == (
            [B] if key.startswith("moving") else list(range(1,B+1)))
        assert [n["flux"] for n in edges] == [0]*(len(edges)-1)+[1]
        if key.startswith("fixed"):
            assert all(n["common"] == "x - 1" for n in edges[:-1])
            assert list(map(S.sympify, edges[-1]["initial"])) == [1,6-6*x]
    assert cubic["fixed_8"]["depth"] == 8 and cubic["moving_8"]["depth"] == 1
    kp2, = rows["kp_quadratic"]["arcs"].values()
    assert (kp2["depth"], kp2["jet_bound"], kp2["bound"]) == (2,2,3)
    kp4, = rows["kp_quartic"]["arcs"].values()
    assert (kp4["multiplicity"],kp4["B"],kp4["depth"]) == (4,1,1)

    for n in range(2,6):
        r, = rows[f"kdv{n}"]["arcs"].values()
        first, = r["tree"]["children"]
        assert first["level"] == "1/3" and not first["flux"]
        for node in first["children"]:
            m = node["incoming"]
            assert m in (1,2) and node["flux"] == m and not node["children"]
            assert Fraction(node["level"]) == Fraction(m+1,3*m)


def test_unrestricted_extremizer_fails_jet_bound():
    # The 04 rational pair can exceed this bound. It is not a reduced wave jet.
    import pytest
    with pytest.raises(ArithmeticError, match="depth violation"):
        depth(predict(x**3-h*(1+x)**3,h**2))
