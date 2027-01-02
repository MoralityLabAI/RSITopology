# KDV-HOLONOMY-08 · How fast can one fixed field grow?

[KDV-HOLONOMY-09](../asymptotic/README.md) studies the large-order question separately for regular arcs and arbitrary covers. It gives sharper split tests, an optimal leading constant for regular branches with one supported jump and linear order for the full coefficient.

**A specified field has a rational optimum, given by a finite maximum.** Multiplicity alone does not specify that optimum. At the same $d=7$ one field has rate one and another has rate three. For the best possible coefficient across fixed fields, there is an exact series for every $d$, with a finite stopping rule under any prescribed degree cap. There is no proved error estimate here for truncating the unrestricted series.

## What is held fixed

Use the [07 convention](../fixed/README.md) over $\mathbb C$. Fix one spatially monic polynomial KP tau $f$, one polynomial numerator $g$ (also monic up to constant normalization), the rational wave $\psi=g/f$, a finite collision point and the spatial coordinate. The two wave equations and bilinear KP hold in three variables. Only the convergent arc $(y(h),t(h))$ through the point changes.

* The first jet is $[\psi:\psi_x]=[fg:fg_x-gf_x]$. Reduce before specializing. Write $d$ for the finite common order at the chosen point.
* $H$ is the maximum number of [Newton edges](../resolution/README.md) below that hole, including translations with constant reduced map. $B$ is the **least integral affine Bézout exponent** of the reduced pair in the original integral arc parameter.
* The fixed-datum rate is the least $R\ge0$ with $H\le RB+C$ on those arcs for a constant independent of the arc. The class coefficient $\rho_d$ is the supremum of those rates. A single field must be fixed before taking the limit in the path sequence. The field may depend on the proposed rate one wishes to exceed.

The following table uses **regular arcs**, with simple disjoint generic divisors. It also applies to the asymptotic optimum over primitive arcs because each fixed field has only finitely many exceptional curve branches and each contributes bounded cost on primitive arcs. Arbitrary covers of an exceptional branch are handled separately by the general formulas.

| $d$ | Sharp regular coefficient | Evidence |
|---:|---:|---|
| 3 | 1 | [07 exclusion](../fixed/GAP.md) and [heat control](WITNESSES.md) |
| 4 | 2 | [Earlier fixed-field example](../fixed/WITNESS.md), included for comparison |
| 5 | $3/2$ | [Triple bound](SMALL.md) and [nonattainment](TRIPLES.md) |
| 6 | 1 | [Quartet separation estimate](SMALL.md) and heat control |
| 7–10 | 3 | [Indicial inequality](BOUND.md) and [three sheets](WITNESSES.md) |
| 11–13 | 3 | [Four-sheet obstruction](QUARTETS.md) and the same three-sheet family |
| 14, 17 | 5 | [Five sheets with two wave choices](SQUARES.md) and [flag exclusions](QUARTETS.md) |
| 21 | 7 | [Seven sheets](SQUARES.md) and the indicial inequality |

At five the value is a supremum. Each fixed field has rate strictly below $3/2$. The fields indexed by $q\ge3$ have rates at least $(3q-1/2)/(2q+4)$, with arbitrarily long paths **in each field**. All other rows have matching single-field realizations.

For unlisted multiplicities, the series has not been simplified to a numerical classification. The first enclosures are $3\le\rho_{15}\le5$ and $3\le\rho_{16}\le4$. The function **interval** in [fan.py](fan.py) evaluates the analytic enclosures. The arbitrary-rank construction and the first space-time scale give, for regular arcs as $d$ grows,
$$
 \sqrt{6d}-O(1)\ \le\ \rho_d\ \le\ \frac{d+1+\sqrt{6(d+1)}}4 .
$$
The [integer test](BOUND.md) is stronger than the displayed upper estimate. Even the order of growth of the class coefficient as a function of $d$ remains open between these bounds.

## Three ways to obtain the coefficient

1. **For a specified field**, use [the finite ray formula](FAN.md). Pick roots of two independent pencil directions and measure their contact $b$. On a common Puiseux cover take the first occupied order $s_j$ of the shared center in each residue class. The sharp answer maximizes $\sum_j(b-s_j)_+/B$ over finitely many resolved rays and residue choices. This also gives extremizing sequences. The final optimization is implemented in [fan.py](fan.py). Algebraic preparation and plane resolution are steps in the proof.
2. **For all fields of degree at most $s$**, [the finite cutoff](CUTOFF.md) proves the largest rate $R_{d,s}$ is rational and attained when the class is nonempty. It gives an explicit, very large stage at which one can round the answer uniquely. This is a termination bound. Direct use of the worst-case cutoff would be impractical.
3. **For unrestricted degrees**, [the polynomial tests](FORMULA.md) give a number depending only on $d$ for both regular and full arc classes. If $a_N$ is the best successful finite score through stage $N$, then
$$
 \rho_d=\sum_{N\ge1}(a_N-a_{N-1})=\lim_{s\to\infty}R_{d,s},\qquad
 H\le \rho_d B+2d.
$$
   One joint minimum after translation suffices to certify a score. Every proposed smaller rate is refuted by dilating one successful example and filling its live residue classes by invertible reparametrization. The field stays fixed. [profiles.py](profiles.py) implements the finite equations, including gcd tests and curve lifting for the full version. The elimination tests were exercised on small instances. The numerical rows above use analytic proofs and specialized polynomial checks.

## Exact paths and negative controls

For the simplest rate-three example put $p=e^{y\partial_x^2+t\partial_x^3}(x^3+x^4)$. Use $f=\Omega(p_x,p(x,-y,t))$ and $g=p_x$ with the [primitive](TRIPLES.md#construction) normalized at zero. The field has $f(x,0,t)=p(x,0,t)^2$. Take $t=-h/(6(1-2h))$ and $y=h^L$ for the finite samples. The records follow the branch starting at $x/h^{1/3}=1$.

| $L$ | Least $B$ | Selected depth | Turns on its final chart |
|---:|---:|---:|---:|
| 3 | 7 | 9 | 1 |
| 5 | 9 | 15 | 1 |
| 8 | 12 | 24 | 1 |

[Chains](chains.json) include every chosen center and cost. A separate Sylvester solve checks the least exponent. [Fields](fields.json) and [larger orbits](wide.json) record symbolic PDE and wave checks before restriction. [Triple data](triples.json) use analytic interpolation for $B$ and exact recursion for the levels. [Pfaffian data](squares.json) check the all-rank coefficient formulas through rank eight.

The [independent checks](test_residuals08.py) substitute the nine field examples and all four triple examples into the reduced polynomial equations. They also recompute the four triple costs $10,12,14,18$ by Sylvester elimination on the untruncated affine pairs.

The growth counts center translations. It does not increase the total projected flux of a fixed hole or imply nontrivial analytic wave monodromy. Missing residue classes reduce the count, and the heat family stays at rate one for all multiplicities.

## Verification and scope of the formal proof

* [OrbitRate.lean](../OrbitRate.lean) proves the recursive bound on the 04 tree under contact hypotheses, the indicial arithmetic and the extra four-sheet estimate.
* [RateFan.lean](../RateFan.lean) checks support counting, the convex ray bound and sharpness along translated rays.
* [SharpRate.lean](../SharpRate.lean) proves the equivalence between the affine bound with field-dependent constants and the supremum of finite scores under explicit coverage and realization assumptions. It also checks the triple estimates and the final finite-cutoff error and rounding inequalities.
* [KPResidues.lean](../KPResidues.lean) proves residue coverage arithmetic and the admissible choice of rank. The [kernel audit](lean.txt) checks 33 new theorems and 75 dependencies with only standard axioms.

The KP analysis, polynomial identities verified in Python, analytic lifting, resolution and derivation of the Lean hypotheses remain outside Lean. The code does not automate the full analytic classification. All 69 Python tests passed in two runs, the 67-test suite and the two additional independent checks.

Use the [pinned environment](../requirements.txt) from the **outputs** directory on CPU. The generators write the exact JSON records. The audit uses a fresh temporary directory and the pinned Lean project.

~~~sh
python rates/fields.py
python rates/chains.py
python rates/triples.py
python rates/wide.py
python rates/squares.py
python -m pytest -q
lake build OrbitRate RateFan SharpRate KPResidues
lake env python rates/verify_rates.py --single
~~~

For a quick lookup from the same directory use the following command.

~~~sh
python -c "import sys; sys.path.insert(0,'rates'); from fan import interval; print(interval(17))"
~~~
