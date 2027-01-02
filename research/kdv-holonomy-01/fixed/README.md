# KDV-HOLONOMY-07 · A single KP field attains the optimal rate

**Yes.** One fixed rational transverse KP field and one fixed rational auxiliary wave attain the [06 growth coefficient](../orbits/README.md) at a finite first-jet hole of multiplicity $d=4$. No solution coefficients, wave choices, spatial coordinates or metrics vary. Only the arc through the same collision point changes.

For every integer $L\ge2$,
$$
 \boxed{H=2L,\qquad B_{\min}=L+3,\qquad
 \lim_{L\to\infty}H/B_{\min}=2=\lfloor(4+1)/2\rfloor.}
$$
Here $H$ counts all Newton edges below the hole, including constant charts, and $B_{\min}$ is the least integral Bézout exponent in the primitive arc parameter. The finite bound from 06 is $2B-2$. The example stays four edges below it. The coefficient of $B$ is sharp.

[Construction and proof](WITNESS.md) · [Other multiplicities](GAP.md) · [Exact records](witness.json) · [Lean audit](lean.txt)

[KDV-HOLONOMY-08](../rates/README.md) continues the fixed-field question with a sharper regular-arc estimate and a finite test of proposed lower bounds.

## The field and paths

Put $p=x^2(1+x)+6t$, $D=p_x$, $A=p_{xx}$. Use
$$
 f=p^2+2y(Ap-D^2)-A^2y^2+24y^3,\qquad
 u=2(\log f)_{xx},\qquad \psi=(D+6y)/f .
$$
The projection is $[\psi:\psi_x]$. Approach the origin on
$$
 y=h^L,\qquad 6t=-4h(1-h)^2/(1+3h)^3 .
$$
The exact square $f(x,0,t)=p^2$ is the key. A small nonzero $y$ splits each of two nearby double roots into a pair of simple field poles. The centers of the pairs lie on conjugate square-root sheets. In fixed coordinates their expansions have a nonzero coefficient at every half-integer grid position, forcing the successive Newton translations.

| $L$ | Least $B$ | Depth $H$ | 06 ceiling | Positive terminal exponents at zero |
|---:|---:|---:|---:|---|
| 2 | 5 | 4 | 8 | 1, 1, 2, 2 |
| 3 | 6 | 6 | 10 | 1, 1, 3, 3 |
| 4 | 7 | 8 | 12 | 1, 1, 4, 4 |
| 6 | 9 | 12 | 16 | 1, 1, 6, 6 |
| 9 | 12 | 18 | 22 | 1, 1, 9, 9 |

**Geometric control.** The fourfold hole always carries four turns of projected flux. The two long branches each carry one positive terminal zoom. The prolonged resolution records the motion of their centers. It does not establish growing flux or nontrivial auxiliary monodromy. A simultaneous simple hole at $x=-1$ is recorded separately.

## How special is four?

For a fixed polynomial tau and auxiliary numerator at one finite germ, assume the [regularity and Puiseux conditions](GAP.md). On arcs with simple, disjoint generic divisors, the bound for $d\ge3,\ d\ne4$ improves to
$$
 H\le d+1+\big(\lfloor(d+1)/2\rfloor-1\big) B .
$$
The argument uses the KP wave equations to exclude large orbits of same-sign pairs. A mixed pair of one zero and one pole behaves differently because its residues cancel. The only leading-profile exception has specialized orders four and one, realized here. The written proof treats arcs contained in exceptional algebraic curves separately and gives a strict asymptotic gap there. This result concerns a fixed field, wave and collision point. It does not classify all possible projections, moving base points, or the optimal smaller rates at other multiplicities.

## Verification and scope

* [FixedKP.lean](../FixedKP.lean) checks the exact critical-sheet parametrization, nonzero coefficient recurrence, normalized jet identities, chart limits, simple bridge roots and terminal profile for arbitrary $L$. It also checks the interpolation limit from its scaled node data and the limiting depth ratio.
* [FixedGap.lean](../FixedGap.lean) proves the stronger bound on the actual 04 recursion under `Regular`, the two contact estimates in [the proof](GAP.md). The KP profile analysis establishing those hypotheses and the exceptional-curve extension are written mathematics.
* [witness.py](witness.py) verifies the PDE and both wave equations before restriction. It runs exact Newton descent and a separate truncated Sylvester calculation for Bézout minimality. The all-$L$ interpolation argument, identification of charts with edges and analytic root lifts are written proofs. The [Lean receipt](lean.txt) covers 25 new theorems and 68 dependencies with standard axioms.
* All 46 Python tests passed. The [witness tests](test_witness.py) recompute the records and check chain order, flux and residues. [Profile tests](test_profiles.py) independently check the leading heat profiles and inverse coefficient.

Use the [pinned Python environment](../requirements.txt) and [Lake project](../lakefile.toml). Run from `outputs/` on CPU.

```sh
python fixed/witness.py
python -m pytest -q
lake build FixedKP FixedGap
lake env python fixed/verify_fixed.py --single
```

The audit combines the source closure in a fresh temporary directory. Omit `--single` for separate module builds. No external execution or training is needed.
