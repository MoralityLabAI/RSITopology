"""Exact rational upper bound on discrete return error. Uses pi < 22/7."""
from fractions import Fraction as F
from pathlib import Path
import json


def certify(N, p=F(1,5)):
    if N < 3 or not 0 < p < 1 or not isinstance(p,F):
        raise ValueError("need a proper circle and rational weight")
    h = F(44,7*N)
    var = p*(1-p)
    third = var*((1-p)**2+p**2)
    lower = 1-var*h*h
    bound = N*third*h**3/(6*(1-var*h*h/2))
    if lower < F(95,100) or bound >= 1:
        raise ArithmeticError("insufficient mesh")
    # For p=1/5 the continuum chord from identity exceeds 1
    # since pi/3 < 2*pi/5 < pi. The reverse triangle inequality suffices.
    return dict(N=N,p=str(p),retention_lower=str(lower),chord_error_upper=str(bound),
                identity_distance_lower=str(1-bound) if p==F(1,5) else None)


if __name__=="__main__":
    rows = [certify(n) for n in (16,32,64,128,256,512,1024,2048,4096,8192)]
    (Path(__file__).parent/"receipts"/"bounds.json").write_text(
        json.dumps(rows,indent=2)+"\n",encoding="utf8")
    print(rows[3])
