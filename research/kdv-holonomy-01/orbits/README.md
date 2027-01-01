# KDV-HOLONOMY-06 · Sharpness of first-jet depth

**The 05 bound is unattainable for every $d\ge3$ and $B\ge2$.** This holds for fixed rational KP waves and for the larger class of reduced rational first jets under the [finite-hole hypotheses](PROOF.md). The case $B=1$ always has one edge.

Let $H$ count all Newton edges below one finite hole of $[\psi:\psi_x]$, including charts with constant reduced map. The multiplicity $d$ is the common order of the two coordinates after generic reduction and specialization. It can differ from the number of colliding field poles. Use an integral Bézout exponent $B$ in the chosen uniformizer. For $K=\lfloor(d+1)/2\rfloor$ the new estimate is

$$
 \boxed{H\le 2+K(B-2)<1+(d-1)(B-1)}\qquad(d\ge3,\ B\ge2).
$$

The same upper bound holds for an integral cap on the joint constant-pair orders. The least such cap can be strictly smaller than the least Bézout exponent.

[Proof of the upper bound](PROOF.md) · [KP constructions](KP.md) · [Exact receipts](sharpness.json) · [Lean audit](lean.txt)

## Why half the multiplicity appears

The logarithmic derivative of the wave has a simple pole with nonzero residue at each distinct local divisor point. At most $d+1$ points are available. Once the denominator of a center exceeds $K$, one of its conjugate disks contains at most one close divisor point. A product estimate bounds how much further the branch can go. The extra resolution available on the finer grid cannot beat the depth bound on its parent grid. The proof counts even the edges at which the reduced chart carries zero flux.

## What is sharp

**One fixed field.** For $f=x^4-12yx^2+24tx+12y^2$ and $\psi=1/f$, the arc $y=t=h$ attains the new estimate at $d=3,B=2$. A family of primitive arcs tangent to the discriminant in the same field gives unbounded $H=B-4$. The number of positive terminal components stays three.

**Varying KP solutions.** For every $d\ge3$, take $r=d+1-2K$ and any integer $\ell\ge1$. Use the polynomial initial data
$$
 P=x^r\left((x^K-h(1+x)^K)^2+h^{\ell+2}\right)
$$
and evolve them by the adjoint heat flows. Every member satisfies the full KP and wave identities. Here $h$ labels the solution and the collision is observed at $y=t=0$. The construction gives
$$
 H=K\ell+2,\qquad B_{\min}=\ell+3+r .
$$
Thus the coefficient $K$ of $B$ is optimal in affine bounds for this larger KP class. For odd $d$ the valuation-cap version is attained exactly. At the least Bézout exponent the family falls short by $K(1+r)$ edges. The exact best additive constant at each $d$ remains open. [KDV-HOLONOMY-07](../fixed/README.md) attains the optimal growth coefficient in one fixed field at $d=4$ and gives a strict gap under fixed-germ hypotheses for the other multiplicities.

| Example | $d$ | Least $B$ | $H$ | 05 ceiling | 06 ceiling |
|---|---:|---:|---:|---:|---:|
| Fixed quartic, transverse arc | 3 | 2 | 2 | 3 | 2 |
| Same quartic, tangent arc $L=11$ | 3 | 13 | 9 | 25 | 24 |
| Varying solutions, $\ell=3$ | 3 | 6 | 8 | 11 | 10 |
| Varying solutions, $\ell=3$ | 4 | 7 | 8 | 19 | 12 |
| Varying solutions, $\ell=3$ | 7 | 6 | 14 | 31 | 18 |
| Varying solutions, $\ell=3$ | 8 | 7 | 14 | 43 | 22 |

The additional edges in the long branches record successive changes of center. Each long branch still has just one positive zoom. These results concern computational depth in a specified projection and coordinates. They do not establish analytic monodromy or additional geometric phase.

## Verification boundary

* [OrbitDepth.lean](../OrbitDepth.lean) proves the recursive bound and strict inequality on the [04 state tree](../Descent.lean). The `Supported` hypothesis encodes contact data at transitions beyond half the divisor budget. The written proof derives the Gauss estimate and contact rules from the reduced wave factorization.
* [KPFamilies.lean](../KPFamilies.lean) checks the cofactor identities, center displacements, normalized charts, bridge roots, the final nonconstant affine limit and the arithmetic obstruction to a smaller slope. The [construction proof](KP.md) supplies the PDE interpretation, exact Bézout minimality, the other branches and the translation from these charts to depth.
* [sharpness.py](sharpness.py) checks the KP identities on free spatial derivatives and verifies the polynomial solutions, trees and exponents independently. The fixed tangent example uses exact arithmetic over $\mathbb Q(\sqrt2)$ for the selected branch. In the remaining tree records each edge lists its path, exponent, incoming weight, orbit size, exclusive flux in turns and accumulated cost. The Bézout cofactors are regenerated, checked, then fingerprinted to keep the receipt compact.
* [Regression tests](test_sharpness.py) reproduce the receipts, verify the terminal orbits and compare against all applicable [04 archive](../resolution/depth.json) rows. All 41 Python tests passed. The [kernel receipt](lean.txt) covers 22 new theorems and 62 dependencies using only standard Lean axioms.

To reproduce on CPU, use the [pinned Python dependencies](../requirements.txt) and [Lake project](../lakefile.toml). From `outputs/` run

```sh
python orbits/sharpness.py
python -m pytest -q
lake build OrbitDepth KPFamilies
lake env python orbits/verify_orbits.py
```

The last command compiles the six relevant Lean modules in a fresh directory and audits named theorems. Add `--single` for a combined compilation.
