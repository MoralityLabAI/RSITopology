# KDV-HOLONOMY-03 · Resolving the flux hierarchy

**The full recursive calculation succeeds for a fixed rational projection along convergent Puiseux paths. Polygon slopes alone fail.** The required inputs are the generically reduced pair of projective coordinates, the coefficients on each joint Newton face and the moving centers obtained by repeated translation. A face can carry positive curvature and still leave part of the flux unresolved.

In one fixed transverse KP solution with $12t=s^3$ and $y=s^{17/8}$, four poles approach on scale $s$. The first jet of the partner wave has eight turns of positive curvature. The prediction was committed before measuring any disks.

| Radius scale | Where the flux goes | Turns |
|---|---|---:|
| $s^{17/24}$ | Outer degree-three profile around zero | 3 |
| $s^{11/8}$ | One moving center starting at $-3s^{7/8}/8$ | 1 |
| $s^{17/8}$ | Four moving centers starting at $\alpha s^{17/16}$ with $3\alpha^4+4\alpha^2+4=0$ | 4 × 1 |
| **Total** | All eight turns accounted for | **8** |

The component masses exclude smaller disks. A large circle around the outer profile also encloses the inner five turns. Each integral turn gives identity phase in the limit. The result concerns the curvature of the **specified projected line**. Trivial analytic return of the meromorphic wave is consistent with every entry.

[Theorem, termination and completeness](THEOREM.md) · [KP derivation and counterexamples](KP.md) · [Exact trees](predictions.json) · [Measurements](measurements.json) · [Lean](../Hierarchy.lean) · [Axiom audit](lean.txt)

![Three scales, the threshold in the transverse path and the missing-term test](hierarchy.png)

## What the controls rule out

- **Identical polygons, different scales.** Two jets from the same KP field and wave have identical monomial supports for $f,g,P,Q$ after the same translation. Changing the path takes three double concentrations at $s^{3/2}$ to six simple ones at $s^2$. Their face roots have different multiplicities.
- **A single Newton edge misses mass.** In the example above the reduced outer map is $[w^3:16]$. The face also contains a common $w^5$. Dropping its fivefold zero would lose most of the flux. A common factor of the **generic** pair must be cancelled before counting. The exact $y=0$ path demonstrates that distinction.
- **A fixed number of center terms is insufficient.** In the deepest test, omitting the sixth term moves the nominal half-flux disk away from its peak. Across the paths $p>2$ there is no uniform finite truncation length as $p$ decreases to 2. [The implicit root equation](KP.md) explains why.
- **A correct total can precede a correct profile.** The deepest example at $s=10^{-64}$ already has all intermediate disk masses within $4.5\times10^{-9}$ turns of their limits. One predicted half-flux disk still contains only $6.93\times10^{-11}$ turns. Early failures remain in the receipt.

| $-\log_{10}s$ | Max. intermediate mass error, deepest path | Inner half-flux disk, first embedding | Same disk with one term omitted |
|---:|---:|---:|---:|
| 32 | 1.00 | $6.92\times10^{-19}$ | below $10^{-20}$ |
| 64 | $4.45\times10^{-9}$ | $6.93\times10^{-11}$ | below numerical resolution |
| 128 | $4.44\times10^{-16}$ | 0.49969968 | below numerical resolution |
| 256 | below numerical resolution | 0.50000000 | below numerical resolution |
| 384 | below numerical resolution | 0.50000000 | below numerical resolution |

Values far below machine precision in absolute turns are recorded for reproducibility. They provide no reliable relative error estimate.

## Measurement protocol

[polygon.py](polygon.py) uses rational exponents and exact algebraic coefficients. An irreducible factor indexes all of its conjugate centers. Each node records the original face, reduced map, multiplicities, center terms and joint orders for its incoming edge. The root's level zero denotes the fixed sphere. The variable `h` in the [receipt](predictions.json) is $s^{1/M}$. The code accepts polynomial inputs over $\mathbb Q[x,h]$ and one nonlinear algebraic extension per path, followed by repeated linear centers in that field. It rejects unsupported further splitting. The theorem covers a larger coefficient class.

[predict.py](predict.py) reruns the exact field and wave checks for four full solutions and produces ten paths. [check_flux.py](check_flux.py) reconstructs $g_x/g-f_x/f$ from the original sliced $f,g$ by independent cancellation. It translates the resulting polynomials at high precision before converting normalized coefficients to complex binary64. The precision accounts for scale separation and incoming multiplicity. Each measurement is repeated with 32 extra decimal digits, using up to 845 digits. The near-collision parameters can be far below binary64's range.

At each of five parameter values, every edge gets a disk with exponent midway between the parent and child exponents. Subtraction of child integrals yields an estimate of the exclusive mass. The original sphere uses the exact degree as its incoming mass. Each positive component also gets three profile circles, centered on its affine zero for a linear face. The limiting target integrates the reduced face and adds any enclosed hole mass. On monomial profiles these are 20%, 50% and 80% of the component mass plus the holes. The nonmonomial transition uses the actual predicted face.

- The audit comprises 445 intermediate disks, 750 profile disks and 65 truncated-center controls. It includes cubic and six-pole KdV, matched-support KP, an axial cancellation and five transverse paths. Conjugate centers are measured individually.
- The boundary mean uses periodic trapezoidal quadrature with doubling from 128 samples. All disks passed by 256 samples. At the two smallest values of $s$ the largest absolute profile error was $3.56\times10^{-15}$ turns or less, and all intermediate and exclusive masses agreed to displayed precision. Repeating the high-precision shift gave unchanged binary64 masses. These comparisons are empirical, without interval enclosures.
- On 250 first profile circles a separate 4,096-edge polar product was compared with the exponential of the measured boundary mass. The worst complex chord error was $1.52\times10^{-5}$ or less. Polar transport checks the phase modulo a turn. The integral supplies the missing integer information.

## What Lean certifies

[Hierarchy.lean](../Hierarchy.lean) adds 18 audited theorems. The principal result `newton_disk` proves convergence of the normalized disk area to the incoming multiplicity on **every strict intermediate scale** after common ramification. It assumes the joint weight inequalities, continuous leading coefficient data with the indicated nonvanishing, regular polar data at punctured parameters and two trace equations identifying the boundary frame. The polar data package the scalar Cauchy–Riemann derivative identities. For an actual polynomial pair, set $F$ equal to its value on the parameterized disk, $v=\partial_r F$, angular speed $2\pi$, $S=\|F\|^2$, $R=F\cdot v$, $T=F\cdot(iv)$, $C=\|v\|^2$ and $E=F\cdot\partial_r v$, with the real dot product. The speed is measured per turn. The local data can be restricted to a smaller parameter interval and continuously extended since the conclusion is local.

- `gram`, `polar_green` and `disk_eq` give the determinant identity, integrated polar divergence and the disk-to-boundary reduction. `boundary_limit` needs nonvanishing only on the limiting circle.
- `split_charge` counts complex roots with multiplicity. `exclusive_limit` subtracts measured child limits. `conserve` proves conservation for every supplied finite forest with the required polynomial decompositions and child budgets.
- The KP lemmas check the exact inner substitution, nondegeneracy at **any** root of the quartic, polynomial derivatives, resolution on the moving root and the limiting boundary profile. `KP.profile` uses continuous center and scale data with prescribed limits. `KP.resolve` identifies the frame at roots. Analytic existence of the moving roots is supplied by the implicit function theorem in [the derivation](KP.md).

The Lean development does not construct the whole Puiseux tree, verify the Python receipts or prove termination and global completeness. Those last two arguments are [mathematical proofs](THEOREM.md). The exact computer algebra and floating-point tests are separate evidence.

## Reproduce

Run from the parent `outputs` directory with Python 3.12 and the [pinned packages](../requirements.txt). All 31 tests in the combined suite passed. All computations use the CPU. No activation banks or neural training are involved.

~~~sh
python newton/predict.py
python newton/check_flux.py
python newton/plot.py
python -m pytest -q
lake env lean Hierarchy.lean
~~~

The [Lake configuration](../lakefile.toml) pins Mathlib. The checked run used the corresponding cached dependency paths and the [pinned Lean executable](../lean-toolchain) directly. The [tests](test_polygon.py) regenerate the exact trees, check each Newton inequality and exercise cancellation, constant changes of coordinates, ramification and a reciprocal chart. [Numerical tests](test_flux.py) check the recorded cases and rerun the deepest path at three parameter values.
