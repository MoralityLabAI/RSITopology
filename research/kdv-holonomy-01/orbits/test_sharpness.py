import json
from fractions import Fraction as Q
from sharpness import ROOT, audit


def test_exact_reproduction():
    rows = audit()
    assert rows == json.loads((ROOT/"sharpness.json").read_text("utf8"))
    assert len(rows["fixed"]) == 3
    assert not any(rows["jet_residuals"].values())
    first = rows["fixed"][0]
    assert (first["d"],first["B"],first["H"],first["bound05"],first["bound06"]) == (3,2,2,3,2)
    for group in ("fixed","moduli"):
        for row in rows[group]:
            assert row["H"] <= row["bound06"] < row["bound05"]
    assert all(row["H"] == row["B"] == row["bound05"] == 1 for row in rows["one_edge"])


def test_terminal_orbits_and_separate_caps():
    rows = json.loads((ROOT/"sharpness.json").read_text("utf8"))["moduli"]
    assert {v["d"] for v in rows} == set(range(3,9))
    for row in rows:
        K,l,r = (row[k] for k in ("K","l","r"))
        assert K == (row["d"]+1)//2
        assert row["B"] == l+3+r
        assert row["H"] == 2+K*l
        assert row["bound06"]-row["H"] == K*(1+r)
        assert Q(row["largest_cost"]) == l+2+Q(r,K)
        at_end = [v for v in row["edges"] if v[0].count(".")==row["H"]]
        assert sum(v[3] for v in at_end)==K
        for path,b,m,_,flux,cost in at_end:
            assert Q(b) == l+Q(2,K)
            assert flux == m == 1 and cost == row["largest_cost"]
            for key,level,_,_,mass,_ in row["edges"]:
                if path.startswith(key+"."):
                    assert Q(level) == Q(key.count("."),K) and mass == 0


def test_prior_physical_paths():
    # Regression check on all finite multiple holes in the 04 archive.
    paths = json.loads((ROOT.parent/"resolution"/"depth.json").read_text("utf8"))["paths"]
    for group in paths.values():
        for rec in group:
            d,B = rec["multiplicity"],rec["B"]
            if rec["chart"]=="x" and d>=3 and B>=2:
                assert rec["depth"] <= 2+((d+1)//2)*(B-2) < 1+(d-1)*(B-1)


def test_tangent_quartic_is_fixed():
    data = json.loads((ROOT/"sharpness.json").read_text("utf8"))
    family = data["tangent"]
    assert family["tau"]==data["fixed"][0]["tau"]
    assert family["inverse_orders"][0][0]==-1
    for arc in family["arcs"]:
        assert arc["H"]==arc["L"]-2==arc["B"]-4
        assert [edge[0] for edge in arc["charts"]]==list(range(2,arc["H"]+1))
        assert all(edge[1]=="0" for edge in arc["charts"][:-1])
        assert arc["charts"][-1][1]!="0"
