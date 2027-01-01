import json
import pytest
from check_flux import ROOT, STEPS, errors, measure

runs = json.loads((ROOT/"measurements.json").read_text())
cases = json.loads((ROOT/"predictions.json").read_text())["cases"]


def test_all_probes():
    assert {(r["name"],r["k"]) for r in runs} == {(n,k) for n in cases for k in STEPS}
    assert len(runs) == len(cases)*len(STEPS)
    for r in runs:
        errs = errors(r)
        assert errs == r["errors"]
        assert errs["precision"] < 1e-10 and errs["doubling"] < 1e-11
        assert errs["polar"] < 2e-5
        if r["k"] >= 256:
            assert max(errs[q] for q in ("edge", "exclusive", "profile")) < 2e-12
        for n in r["nodes"].values():
            for v in n["probes"]:
                assert len(v["measured"]) == 3*bool(n["flux"])
                if v["truncated"] is not None and r["k"] >= 256:
                    assert abs(v["truncated"]) < 1e-12
                    assert abs(v["measured"][1]-.5) < 1e-12


@pytest.mark.parametrize("k", [32,64,256])
def test_deepest_case_live(k):
    name = "nested_17_8"
    record = next(r for r in runs if (r["name"],r["k"]) == (name,k))
    live = measure(name, cases[name], k)
    for path, node in live["nodes"].items():
        for v, saved in zip(node["probes"],record["nodes"][path]["probes"], strict=True):
            for key in ("incoming", "exclusive", "target", "measured", "truncated", "phase_chord"):
                assert v[key] == pytest.approx(saved[key], abs=1e-10)
    errs = errors(live)
    if k == 32:
        assert errs["edge"] > .99
    if k == 64:
        assert errs["edge"] < 1e-7 and errs["profile"] > .79
    if k == 256:
        assert errs["profile"] < 2e-12
