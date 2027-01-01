# KDV-HOLONOMY-04 · Termination and completeness

**For a primitive, generically reduced rational projection, the Newton hierarchy has a sharp finite depth bound. No positive projected curvature flux survives between its scales.** These statements use the coefficient and regularity assumptions below.

Start in a hole of multiplicity $d$, meaning a common zero of the two specialized coordinates. Take the input parameter $t=s^{1/M}$ so the starting coefficient valuations are integral. If $B$ is an integral Bézout exponent in units of $t$, then the number of Newton zooms on any branch starting in that hole satisfies

$$
 \boxed{h\le 1+d(B-1)} .
$$

The initial sphere has depth zero. Every zoom counts, even when its reduced map is constant. On the whole sphere one may replace $d$ by the degree $D$ and use a common certificate exponent. A Bézout certificate is an identity $UP+VQ=t^B$ with integral coefficient germs. Its exponent need not be minimal. This sharp worst-case result replaces the factorial estimate of [03](../newton/THEOREM.md).

[Proof and assumptions](PROOF.md) · [Depth receipts](depth.json) · [Moving annuli](necks.json) · [Lean audit](lean.txt)

Lean 4.35.0 checked **89 new theorems** with only standard axioms. All **35 Python tests** passed. The exact tree and quadrature checks are separate from the formal proofs.

### What the formalization proves

| Question | Lean result |
|---|---|
| How fast can denominators grow? | [Resolution.lean](../Resolution.lean) proves sparse root multiplicity, constructs the next joint face by minimization and proves the cost inequality. The center denominator times the current multiplicity never exceeds $d$. |
| Is termination assumed? | [Descent.lean](../Descent.lean) works with finite spatial degree and possibly infinite parameter series. It translates the whole array. `State.terminates` proves well-foundedness, `State.resolve` constructs the tree and `State.complete` sums its reduced degrees. |
| Can a different Puiseux center reveal a missed component? | [Visibility.lean](../Visibility.lean) proves `State.exhaustive`. Every nonconstant initial pair with a finite Puiseux center and rational radius exponent is found at that scale after ignoring terms that just translate the limiting chart. |
| Is the bound attained? | [Sharp.lean](../Sharp.lean) proves the normalization, limiting pairs and successive center identities for $[x^d-t(1+x)^d:t^B]$. This family attains the bound for arbitrary positive $d,B$. Sharpness is for the class of rational projections. |
| Could flux hide off the power-law grid? | [NoEscape.lean](../NoEscape.lean) proves a joint three-variable limit and a uniform estimate. The raw boundary integrals converge for arbitrary moving radii between successive scales. |
| Do the formal and analytic statements use the same edges? | [Certification.lean](../Certification.lean) derives the ramified weights of each generated state. It subtracts the larger child cuts from the smaller incoming cut, then sums the captured mass on the resolved tree. |
| What happens at infinity? | [Compactification.lean](../Compactification.lean) reverses the coordinates to degree $D$, checks the deficit at infinity, and proves `Sphere.conserved`, `Sphere.allGaps_limit` and `Sphere.no_escape` for all finite and infinite holes together. |

### Why the no-escape statement is stronger than a degree count

Normalize the parent chart to unit radius and write the next radius as $z^L$ in a common local parameter. Choose any two cuts $0<R_-(z)\le R_+(z)$ such that $R_+\to0$ and $z^L/R_-\to0$. Both disks have limiting mass equal to the same incoming multiplicity. This holds for logarithmically varying cuts. Leaving out the entire annulus still recovers the full flux in the limit. Any nonnegative contribution supported there is squeezed to zero.

The projected area is in turns, one turn equal to $2\pi$. [Hierarchy.lean](../Hierarchy.lean) supplies the polar disk identity. Application to actual curvature requires the same regular holomorphic frame on each disk after generic reduction, the physical angular direction and the common positive measure. The coefficient units must be continuous at zero, as they are for convergent Puiseux germs after extraction of powers. The formal series proof uses a uniform bound on the translated constant coefficients, supplied by an evaluated Bézout identity. The code does not construct a convergent Puiseux parametrization from an arbitrary PDE, prove a bound on the number of zero-mass extrema, or infer nontrivial meromorphic monodromy.

### Evidence and limits

The [depth audit](audit.py) independently clears poles in Bézout cofactors, reconstructs all ten earlier polynomial trees and checks the branch inequalities. Twenty-four extremizers with $1\le d\le6$ and $B\in\{1,2,3,5\}$ attain equality. For $d=6,B=5$ the deepest branch has 25 zooms and the tree has 145 nonroot nodes.

| Physical case | Starting $d$ | Certificate $B$ | Actual depth | Worst-case bound |
|---|---:|---:|---:|---:|
| Cubic KdV | 3 | 6 | 2 | 16 |
| Six-pole KdV | 8 | 15 | 2 | 113 |
| Axial partner KP | 4 | 3 | 1 | 9 |
| Transverse partner KP, $p=17/8$ | 8 | 116 | 9 | 921 |

The bound can be very loose for a particular wave. The physical examples test its validity. Equality comes from a separate rational family.

The [annular test](necks.py) uses $s=10^{-k}$ and edge exponents $b_0<b_1$. It removes the region between $k^p s^{b_1}$ and $s^{b_0}/k^p$, checking nesting and disjoint siblings. Here $p=1$ for KdV and $p=3$ for KP to accommodate its large center corrections. This logarithmic multiplier is independent of the KP path exponent. Each entry is the sum of absolute disk differences over all edges, in turns.

| $k$ | KdV, 8 annuli | KP, 29 annuli |
|---:|---:|---:|
| 128 | $2.803\times10^{-5}$ | $4.042\times10^{-13}$ |
| 192 | $1.246\times10^{-5}$ | $3.575\times10^{-14}$ |
| 256 | $7.007\times10^{-6}$ | $6.772\times10^{-15}$ |
| 384 | $3.114\times10^{-6}$ | $1.110\times10^{-16}$ |

Translation is repeated at 32 extra decimal digits before binary64 angular quadrature. A KP subtraction reached $-1.11\times10^{-16}$ at $k=128$. The receipt preserves the sign. Differences near floating-point resolution are numerical checks only. The limiting certificate comes from the Lean argument.

### Reproduce

From `outputs` use the [Python requirements](../requirements.txt), [Lean toolchain](../lean-toolchain) and [Mathlib pin](../lakefile.toml). With these dependencies available, all checks run locally on CPU.

~~~sh
python resolution/audit.py
python resolution/necks.py
python -m pytest -q
lake env python resolution/verify_lean.py --single
~~~

The recorded audit uses `--single` to load Mathlib once and check the declaration bodies together with their local sections preserved. Omit the flag for separate module builds. Both modes use a fresh directory. The verifier records normalized source hashes and rejects warnings, failed elaboration, missing theorem reports and axioms outside the standard set. The previous disk lemma was generalized to a product parameter space for the joint limit.
