# KDV-HOLONOMY-09 · Growth of the fixed-field coefficient

**The square-root estimate is sharp for one supported increase of denominator. For arbitrary regular arcs its optimality remains open here.** If arbitrary covers of exceptional cancellation curves are included, the sharp order is linear. These statements use different arc classes in the [08 definition](../rates/FORMULA.md#quantifiers).

Fix a spatially monic rational KP datum, a finite collision point, the wave and the spatial coordinate. On each convergent integral arc in the two times, reduce the affine first jet before specialization. Write $d$ for its hole order, $B$ for the least integral global Bézout exponent and $H$ for maximum Newton depth, including constant translations. The class coefficient is the infimum of $R$ such that every fixed datum admits a constant $C$ with $H\le RB+C$ on all allowed arcs of order $d$. This quantifier matters. Varying the field at every step in a sequence of growing depths would give a different problem.

| Arc class | Certified result |
|---|---|
| Regular, with simple disjoint generic divisors, or primitive in the sense of 08 | $\sqrt{6d}-O(1)\le\rho_d\le(d+1+\sqrt{6(d+1)})/4$ from [08](../rates/README.md). The gap persists. |
| Regular paths with at most one supported increase along the branch being counted | The optimal coefficient is $\sqrt{6d}+O(1)$ with leading constant $\sqrt6$. |
| Regular paths with at most $j$ supported increases per branch | The coefficient is at most $(6(d+1))^{1-2^{-j}}$. |
| Full, including repeated covers of cancellation curves | $d/5-6<\rho_d^{\rm full}\le\lfloor(d+1)/2\rfloor$ for $d\ge55$, and $\rho_{18k+33}^{\rm full}\ge (18k+33)/3$ for all $k\ge0$. The leading constant is undetermined. |

## The regular obstruction

A jump from the incoming denominator $e$ to $eq$ is supported if the selected open disk retains at least two distinct divisor points. The count stops at the first jump losing that support. For a particular branch the depth estimates count only the jumps along that branch. Equivalently, for the restricted maximum one may stop every branch just before it would exceed the prescribed number of supported jumps. The lower witness needs just the distinguished branch of the [08 construction](../rates/SQUARES.md).

* [JUMPS](JUMPS.md) proves $e(q+1)(q+2)\le 6(d+1)$ at every supported jump. It uses nested free solution spaces in the scaled spatial variable. The time derivative forces a second or third derivative symmetry. Rotation then requires a gap between polynomial degrees. The contact estimate pays for the entire tail after support is lost.
* [SHEARS](SHEARS.md) raises the two factors to $q+4,q+5$ when $q\ge32$, and to $q+7,q+8$ when $q\ge64$ and another supported jump follows. It gives a more general bound involving the product of subsequent factors. It also exhibits a linear sequence of integer budgets without claiming a KP realization.
* [QUADRATIC](QUADRATIC.md) gives $(q+1)^2\le a+n$ on post-initial quadratic charts with $a+n$ parent points. It proves simplicity of the nonzero Wronskian roots in the excluded range via a Cauchy matrix and the [compound matrix argument](https://www-home.htwg-konstanz.de/~garloff/JMAA-4.pdf). The same method excludes $2q>h_*$ for a cubic chart with one progression of pivots after stripping.
* [THRESHOLD](THRESHOLD.md) proves that even factors and factors with a later supported jump satisfy $e(q+10)(q+11)\le6(d+1)$ for $q\ge96$. For every $q\ge32$ coprime to six, at $6(d+1)=(q+4)(q+5)$ it gives the exact value $\rho_{d,\le1}=q$. This sharpens the lower bound on the unrestricted regular coefficient on these two infinite sequences. The [ten explicit fields](thresholds.json) include four that attain the strengthened single-jump bound.

For the restricted maximum over branches with at most one supported jump this yields an explicit enclosure for $d\ge209$,
$$
 \sqrt{6(d+1)}-19 \ \le\ \rho_{d,\le1}\ \le
 \left\lfloor\frac{\sqrt{24(d+1)+1}-9}{2}\right\rfloor.
$$
The left side uses the rank selection in `KPCovers.regular_witness` and the [one-jump realization](JUMPS.md). On the right, the displayed bound already allows 31, and any larger factor must satisfy the strengthened inequality of SHEARS.

For example, a family with $H-d-1\ge c(d+1)B$, $B>0$, $0<c\le1$, would require
$$
 2^j\ge \frac{\log(6(d+1))}{\log(6/c)} .
$$
This follows immediately by taking logs of the product bound in JUMPS. For a fixed number of jumps the rate is sublinear. Even two jumps still leave a gap above the square-root scale. To close it one needs control of the vanishing orders at a **nonzero** root of a rotating flag, jointly with the next admissible chart, or a realizable family exploiting such roots. A numerical list of permissible sizes does not settle this.

## The full coefficient

[COVERS](COVERS.md) constructs a genuine polynomial KP tau by a bordered binary transformation. On the time axis the background has a persistent common power of $x$ in the two divisors. Removing it leaves only linearly many distinct points in the rank. A perturbation splits the moving double roots arbitrarily late. For each perturbation order fix the field first, then take unbounded covers and invertible changes of parameter. Only after computing that fixed-field lower bound is the perturbation order increased. The estimates are lower bounds on the supremum and do not assert its attainment.

The [five general examples](covers.json) and [four component-wave examples](components.json) record orders and live residue classes. The latter wave uses the last component of the binary wave column. Polynomial identities and the early terms of the roots use exact rational arithmetic. Squarefree tests of specialized polynomials use good reduction with degrees retained. The finite examples check the calculation. The proof for all ranks is in COVERS.

The [independent PDE check](test_pde09.py) forms the full three-variable determinants over $\mathbb Q$ for rank three, $K=3$, $c=\eta=\delta=1$ and $w=H_{10}$. The tau has spatial degree 35 and the two numerators have degrees 18 and 44. It checks every coefficient of the primitive gradients, the bilinear KP residual and both wave residuals for each numerator. In Hirota notation the wave tests are $(D_y-D_x^2)g\cdot f=0$ and $(4D_t-D_x^3-3D_xD_y)g\cdot f=0$. Division by $f^2$ and substitution of the first equation give the two wave equations of 08. This small $K$ tests the differential identities only.

## Verification

Run on CPU in the [pinned environment](../requirements.txt) from the **outputs** directory.

~~~sh
python asymptotic/covers.py
python asymptotic/thresholds.py
python -m pytest -q asymptotic
python -m pytest -q
lake build KPJump KPDepth KPCovers KPShear KPThreshold
lake env python asymptotic/verify_asymptotic.py --single
~~~

The [kernel receipt](lean.txt) covers 134 theorems including 35 new ones, using only standard axioms. The audit compiles a fresh combined source with dependency hashes and checks theorem dependencies individually.

All 83 distinct Python tests passed across two runs. The earlier full run collected 77 tests. The focused run collected all 14 phase-09 tests, including the additional three-variable wave, cubic progression and threshold checks.

| File | Formal scope |
|---|---|
| [KPJump.lean](../KPJump.lean) | Integer gap estimates and the iterated product bound |
| [KPDepth.lean](../KPDepth.lean) | Extraction of a chain on the Newton tree under chart and contact hypotheses, including the tail after support loss |
| [KPShear.lean](../KPShear.lean) | Large-rotation arithmetic, possible row indices, the binomial obstructions and a negative counting model |
| [KPCovers.lean](../KPCovers.lean) | Rank selection, signed orders, and slope implications with a fixed field before the unbounded sequence |
| [KPThreshold.lean](../KPThreshold.lean) | Discriminant obstructions, the strengthened jump estimate under chart hypotheses, and the two threshold families' arithmetic |

The KP identities in arbitrary rank, passage to the scaled limiting flags, sign argument, analytic lifting, valuation and interpolation estimates are written mathematics. In particular Lean assumes the geometric chart estimates and the existence of the indicated sequences. It does not derive either directly from the KP PDE.
