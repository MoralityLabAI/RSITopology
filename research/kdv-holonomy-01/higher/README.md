# KDV-HOLONOMY-02 · Higher rational collisions

**The square law fails even for six-pole KdV.** Keep one physical solution, one auxiliary wave and the first-derivative projection. Six simple critical centers concentrate at radius proportional to $s^2$. A double center in the very same collision concentrates at $s^{3/2}$. Here $s$ measures pole separation. The double center lies away from the poles in the scaled coordinate. This explains why the [two examples from the first experiment](../COLLISION.md) were insufficient to identify the general rule.

### The surviving theorem

For the projected line $[1:s^{-k}R(x/s)]$ and a finite zero of order $r$ of the **reduced** ratio $R$, write $R(\zeta+z)=cz^r+O(z^{r+1})$, $c\ne0$. Then
$$
 R_{\rm half}\sim |c|^{-1/r}s^{1+k/r},\qquad
 \lim_{L\to\infty}\lim_{s\to0}\frac1{2\pi}
 \int_{|x-s\zeta|\le Ls^{1+k/r}}\!\!\!\!\!dA=r.
$$
$R_{\rm half}$ encloses half the local limiting curvature mass. A first jet pairs the wave value with its first spatial derivative. In that observation $k=1$, so the square law requires $r=1$. Integer mass can give identity holonomy. At half the mass of a double center the limiting phase is already a full turn.

[Theorem and invariant content](THEOREM.md) · [KdV and KP derivations](EXAMPLES.md) · [Lean proofs](../Concentration.lean) · [Axiom check](lean.txt)

![Radius measurements and split KP branches](scales.png)

### Results

| Test | Predicted radius exponent | Measured exponent |
|---|---:|---:|
| KdV six poles, first jet at a simple center | 2 | 2.000000 |
| Same field and wave, first jet at the double center | 3/2 | 1.500000 |
| Same field and wave, second derivative paired with the value | 3 | 3.000000 |
| KdV 21 poles, first jet at zero | 3/2 | 1.500000 |
| KP four poles, first wave | 3/2 | 1.500000 |
| Same wave with derivative weight multiplied by four | 3/2 | 1.500000 |
| Same KP field, different wave, outer scale | 3/4 | 0.750000 |
| Varying KP seed families of degrees 5 and 8 | 5/4 and 8/7 | 1.250000 and 1.142857 |

Three distinctions matter.

1. **Geometry of a fixed observation.** A local scalar frame change or constant unitary basis change leaves the projected curvature invariant. A fixed nonsingular reweighting preserves the exponent and local degree. The weight-four test halved the radius prefactor.
2. **Choice of observation.** The four-pole KP field supports two legitimate waves with different observed degrees, seven and four. Their concentration scales differ. The explicit meromorphic wave sectors have trivial analytic return. The projected phase has no universal interpretation as a singularity invariant.
3. **Choice of path.** In one fixed transverse KP field, $y=-s^{2+p}/2,\ t=s^3/12$ splits the double centers. The theorem gives $2-p/2$ for $0<p<1$ about the actual moving zeros. The six fitted branches agree with $1.875,1.75,1.625$ to within $5.4\cdot10^{-6}$. The unbounded-order examples vary the solution coefficients and have a different scope.

### How the result was checked

- [20 exact cases](families.json) include seven KdV staircase indices up to 36 poles. [families.py](families.py) checks the bilinear identity, integrated flow, potential, both auxiliary equations, KdV reduction where applicable, scaling and rational factorization. Integer orders are determined by squarefree factorization after cancellation, independent of the radius fits.
- [79 accepted radii](radii.json) use [a log-radius bisection](measure.py) with no predicted exponent in the bracket. It targets $r/2$ units by the boundary integral on a pole-free **line chart**. A conservative coefficient bound protects the denominator. At degree eight the two largest $s$ values fail to bracket the target within that bound. They remain in the receipt as rejections. The fit uses the same five smallest $s$ for all nine series. Shifted double precision at 64 and 128 nodes is cross-checked by direct unshifted 110-digit evaluation, then by 512-node real-plane polar transport, reversal and gauge tests from the first simulator. Polar transport checks the phase modulo a turn. Only the boundary integral measures unwrapped mass.
- [30 moving-center radii](unfold.json) use [the transverse perturbation](unfold.py) at 140 digits for center finding and unshifted checks. Both branches are fitted over the last three scales. Numerical errors are empirical stability checks. The exact powers come from the local analytic calculations.
- [Concentration.lean](../Concentration.lean) proves the resolved profile and derivative, competing-power limits, convergence of polar-coordinate disk integrals for moving germs with balanced weights, their explicit limiting mass and total charge, plus scalar and unitary invariance. The six-pole specialization verifies the rational factor, its regular unit, and the two different pulled-back density limits. The cubic-factor exclusions are conditional on the stated reduced equations. The derivation of the PDE families, global degree argument, reduction of the transverse paths to those germs and the half-radius squeeze are written proofs outside Lean.

In the Lean disk statement, $Q=L^2$, and the angular parameter ranges over one turn. Use $\mathrm{dir}(\theta)=e^{2\pi i\theta}$ for ordinary area. The proof allows any continuous unit direction because the limit is radial. It uses continuous extensions of the coefficient and its derivative with their derivative relation required only near the origin. Holomorphic germs can be restricted to a smaller closed polydisk and extended by radial retraction. The limit only sees that smaller neighborhood. The higher-order poles of the wave ratio away from the center cause no obstruction.

### Reproduce locally

From the parent directory containing [requirements.txt](../requirements.txt), use Python 3.12 with those packages. The scripts are CPU only. No model, network, external activation data or training is needed.

~~~sh
python higher/families.py
python higher/measure.py
python higher/unfold.py
python higher/plot.py
python -m pytest -q
lake env lean Concentration.lean
~~~

The [Lake configuration](../lakefile.toml) pins Mathlib and the [toolchain](../lean-toolchain) selects Lean 4.35.0. A fresh environment needs its dependencies available first. The verification run used the corresponding prebuilt local library paths with the Lean executable directly.
