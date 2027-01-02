"""Cross-check all binary and triple samples with the reduced polynomial equations."""
from pathlib import Path
import json
import sys

ROOT = Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT))
from fields import example
from triples import seed
from chains import bezout, h, QQ
from wide import S, x, y, t, residuals


def test_all_sample_equations():
    # The fields generator uses the rational potential and wave. This path
    # uses the independent polynomial identities verified in test_wide.
    for name, key, generate in [("fields","d",example),("triples","q",seed)]:
        for record in json.loads((ROOT/(name+".json")).read_text("utf8")):
            value = record[key]
            f,g,_ = generate(value)
            equations = residuals(*(S.Poly(v,x,y,t,domain=S.QQ) for v in (f,g)))
            assert all(v.is_zero for v in equations), (name,value)


def test_triple_sylvester():
    # Use the full affine pair before the local chain truncation.
    for record in json.loads((ROOT/"triples.json").read_text("utf8")):
        q = record["q"]
        f,g,c = seed(q)
        path = {t:-h/6, y:-c*h**q/(12*(q+1))+h**(q+1)}
        a,b = [S.Poly(v.subs(path),x,h,domain=QQ) for v in (f,g)]
        assert bezout([a*b,a*b.diff(x)-b*a.diff(x)])==record["B"]==2*q+4
