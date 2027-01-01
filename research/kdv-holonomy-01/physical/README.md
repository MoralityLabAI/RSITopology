# KDV-HOLONOMY-05 · Can a physical collision attain the depth bound?

**Yes for a simple hole of a fixed transverse KP wave, at every positive depth. For multiple finite holes, equality requires $B=1$. For an isolated KdV time collision in the class below, the depth is exactly two.**

The observable is the first jet $[\psi:\partial_x\psi]$ in the fixed spatial variable. Use the [04 convention](../resolution/PROOF.md). Cancel the generic gcd, remove any common parameter factor and then specialize. The number $d$ is the common order of the specialized pair at one finite point. $H$ counts all edges below that hole, including constant reduced charts. $B$ is any integral Bézout exponent in the chosen uniformizer $h$. Use the least such exponent when testing sharpness. A bound on the joint constant-term valuation at every translated center suffices for an upper bound.

| Fixed wave or class | Result |
|---|---|
| Arbitrary rational projection in 04 | $H\le 1+d(B-1)$, sharp |
| Reduced rational wave jet, finite $d\ge2$ | **$H\le 1+(d-1)(B-1)$** |
| KP cubic, $d=1$ | $H=B$ for arbitrary $B$, one positive zoom |
| KP quadratic, $d=B=2$ | $H=2$, equality in the improved bound |
| KP quartic, $d=4,\ B=1$ | $H=1$, equality already in 04 |
| Fixed KdV time collision, zero-energy meromorphic wave | $H=2$, with terminal exponents $2/3$ or $1/2$ in time |

The improved estimate excludes every higher-multiplicity extremizer with $B>1$. The follow-up [KDV-HOLONOMY-06](../orbits/README.md) proves that even this improved estimate is strict for every $d\ge3$ and $B\ge2$. The bound uses a property of logarithmic derivatives shared by many waves. The two-edge KdV theorem uses the equations of motion. Neither assertion extends automatically to another projection, a hole at infinity, or an $h$-singular change of frame.

[Full first-jet bound](PROOF.md) · [Exact receipts](collisions.json) · [Lean audit](lean.txt)

## A fixed KP extremizer

Set $u=2(\log f)_{xx}$ and use the [02 flow conventions](../higher/EXAMPLES.md). Choose

$$
 f=x^3-6xy+6t,\qquad \psi=1/f,\qquad [P:Q]=[f:-f_x].
$$

The identities $f_y=-f_{xx}$ and $f_t=f_{xxx}$ give a transverse KP solution with its auxiliary wave. The [symbolic audit](collisions.py) checks both wave equations, the bilinear identity, the integrated KP equation and the potential relation on all of space-time before restricting the parameters. At $(x,y,t)=(1,1/2,1/3)$ two field poles meet. The specialized pair has common factor $x-1$ of order one.

For any integer $B\ge1$, put $a=(1-h)^{-1}$, $y=a^2/2$, $6t=2a^3+h^B$. The arc is primitive since $y'(0)=1$. All coefficients of the original solution and wave remain fixed. On this arc

$$
 f=(x-a)^2(x+2a)+h^B,\qquad Q=-3(x-a)(x+a),\qquad
 \operatorname{disc}_x f=-27h^B(4a^3+h^B).
$$

Two simple roots approach $a$ at distance of order $|h|^{B/2}$, while the third tends to $-2$. Evaluation at $x=a$ forces the Bézout exponent to be at least $B$. For the reverse inequality write $z=(1-h)x$, $D=h^B(1-h)^3$, $R=D+2+2z$ and $(p,q)=(1-h)^3(P,Q)$. Then

$$
 3(1-h)Rp+(zR-4)q=3(1-h)D(4+D).
$$

For $1\le j\le B$, set $x=1+h+\cdots+h^{j-1}+h^j w$. Since $x-a=h^j(w-a)$, dividing the pair by $h^j$ gives

$$
 (0,-6(w-1))\quad(j<B),\qquad (1,-6(w-1))\quad(j=B)
$$

in the limit. Each nonterminal chart has just one simple common root at $1$. The next substitution is $w=1+h w'$. These are successive Newton edges because the incoming degree is one, the slope term survives, and the new constant term first ties at the stated scale. The last chart has degree one and no holes. Thus $H=B=1+d(B-1)$.

**What is invariant here?** In the moving coordinate $x=a+X$ the same arc gives one edge at $X=h^B w$ with limit $(1,-6w)$. The discriminant order, terminal width and one turn of limiting projected flux agree. The number of intermediate translations changes from $B-1$ to zero. This example proves sharp computational depth in fixed coordinates. It supplies no evidence of extra geometric phases or wave monodromy.

For two boundary cases the elementary reduced pairs are useful.

* Take $f=x^2+2y$, $g=2x$, $\psi=g/f$, $2y=h$. The pair $[x(x^2+h):h-x^2]$ has $d=2$. The first face at $1/2$ splits into two simple holes. Each ends at exponent $1$. Modulo $x^2-h$ the first coordinate is $2hx$, whose inverse is $x/(2h^2)$, so $B=2$.
* Take the [03 quartic partner](../newton/KP.md), $y=0$, $12t=h$. Cancel the generic common $x^4$ first. The pair $[x(x^3+2h):6h]$ gives $d=4,\ B=1$, and a single degree-four face at $1/4$.

## Why a fixed KdV time collision takes exactly two zooms

Translate a finite collision to $x=t=0$. Assume a fixed rational KdV solution with analytic local tau $f$ and a nonzero meromorphic zero-energy wave $\psi=g/f$ with analytic $g$. Assume $f(x,0)$ has order $M\ge2$ and $g(x,0)$ is not identically zero. The equations are
$$
 4u_t=6uu_x+u_{xxx},\qquad \psi_{xx}+u\psi=0,\qquad
 4\psi_t=2u\psi_x-u_x\psi .
$$
The last equation follows from the auxiliary time equation using the spectral equation. Use primitive time $h=t$ up to a constant factor. Varying other hierarchy parameters or solution coefficients along the arc is outside this argument.

**Weighted initial forms.** Write $E=\operatorname{ord}_{x=0}\psi(x,0)$. Indicial balance gives $E(E-1)=2M$, so $M=n(n+1)/2$ with $n\ge2$ and $E=-n$ or $n+1$. At fixed nonzero $x$, the coefficient of $t^j$ in $u$ has order at least $-2-3j$ in $x$. Induct on $j$ using the flow. Each term for the next coefficient loses at most three powers. The wave time equation gives the analogous bound $E-3j$ for $\psi$. For $j>0$ the coefficient of $t^j$ in $\log(f/f(x,0))$ is meromorphic with order at least $-3j$ by twice differentiating in $x$. Exponentiating and multiplying the series gives orders at least $M-3j$ and $M+E-3j$ for $f,g$.

Consequently at $x=sZ,t=s^3$ the leading polynomials $F,G$ after division by $s^M,s^{M+E}$ have degrees $M,M+E$. Put $U=2(\log F)''$ and $V=G/F$. Equating leading terms away from the finite roots, then using rational identities, yields
$$
 \tfrac43(-2U-ZU')=6UU'+U''',\qquad V''+UV=0,\qquad
 (6U+4Z)V'=(3U'+4E)V .
$$
For the time derivative, a weighted term $s^k A(x/s)$ contributes $s^{k-3}(kA-ZA')/3$ at fixed $x$.

**No hidden shared leading factors.** At a root of $F$ of multiplicity $p$, $U$ starts with $-2p/(Z-c)^2$. The order $-5$ coefficient in the first equation is $48p-48p^2=0$, forcing $p=1$. If $V$ has order $k$ there, the last equation forces $-4pk=4p$, so $k=-1$. In particular $G(c)\ne0$. At ordinary points $V''+UV=0$ makes every zero of $G$ simple. It follows that $FG$ and $J=FG'-GF'$ are coprime. These disjoint simple leading roots also exclude generic cancellations in this cluster.

At any zero of $J$, $V$ is finite and nonzero and $V'=0$. The last equation forces $U'=-4E/3\ne0$. A zero of $V'$ of order at least three would force $U=-V''/V$ to vanish to order at least two. Thus each zero of $J$ has multiplicity $m=1$ or $2$.

**The two edges.** Here $d=2M+E-1\ge3$, $\deg J=d$ since $E\ne0$. The raw pair $[fg:fg_x-gf_x]$ at the similarity scale is
$$
 s^d[\,sFG+O(s^2):J+O(s)\,].
$$
A local common unit multiplies both coordinates harmlessly. Since $J$ cannot be a pure degree-$d$ monomial, there is a lower tie, and the weighted bounds exclude earlier ties. The first edge at $t^{1/3}$ has zero flux. Near each root $c$ of $J$ substitute $Z=c+s^{1/m}w$. After one more factor $s$, the leading pair is $((FG)(c),J^{(m)}(c)w^m/m!+C_c)$ with $C_c$ the next coefficient at the center. The nonzero first coordinate precludes any further hole. Integrality of the powers of $s$ leaves no earlier intermediate tie. Hence the terminal exponent is $(m+1)/(3m)$, and that child carries $m$ turns. The $d$ turns sum over the roots of $J$. Translation to any one of these centers shows $B\ge\lceil(d+1)/3\rceil\ge2$.

The depth count uses time itself, up to a constant factor. A nonlinear ramified substitution $t=c h^r(1+O(h))$ can introduce additional center terms before the terminal scale.
## Receipts and verification

The [exact generator](collisions.py) reruns the [02 full PDE verifier](../higher/families.py), the [03 joint Newton algorithm](../newton/polygon.py) and the [04 Bézout audit](../resolution/audit.py). A unit leading coefficient of $P$ allows integral reduction modulo $P$. The degree-reduced inverse of $Q$ in this quotient is unique over the coefficient field. Each saved identity $UP+VQ=h^B$ has $\deg_x V<\deg_x P$ and at least one unit coefficient of $V$. A smaller exponent would give a second integral representative of $V$ divisible by $h$, impossible. This checks minimality for the affine chart of every row.

| Wave and path | $d$ | Least $B$ | 04 bound | Jet bound | Measured $H$ |
|---|---:|---:|---:|---:|---:|
| KP cubic in fixed coordinates | 1 | 1, 2, 3, 5, 8, 13 | $B$ | $B$ | $B$ |
| Same cubic, moving coordinate | 1 | 8 | 8 | 8 | 1 |
| KP quadratic | 2 | 2 | 3 | 2 | 2 |
| KP quartic partner | 4 | 1 | 1 | 1 | 1 |
| KdV $\theta_2$, $3t=h$ | 3 | 2 | 4 | 3 | 2 |
| KdV $\theta_3$, $3t=h$ | 8 | 5 | 33 | 29 | 2 |
| KdV $\theta_4$, $3t=h$ | 15 | 10 | 136 | 127 | 2 |
| KdV $\theta_5$, $3t=h$ | 24 | 16 | 361 | 346 | 2 |

These are exact arithmetic results. Each KdV row uses $g=\theta_{n-1}$. The [regression tests](test_physical.py) also pass an unrestricted 04 extremizer through the jet bound check and require rejection.

### Scope of the Lean proof

* [Physical.lean](../Physical.lean) derives minimal lattice labels on reachable paths of `Resolution.State`, proves the finite divisor counting estimate and sharpens the depth invariant. `Physical.all_paths` applies to every descendant given the two local contact rules and disjoint disks in `HasDivisor`. The [factorization argument](PROOF.md) justifies those hypotheses for the specified jets.
* [Waves.lean](../Waves.lean) checks the pole and critical-point balance implications. `Waves.kdv_depth` uses an integral array, the leading derivative face at $1/3$ with zero intercept and a nonvanishing next value coordinate at each hole. It derives the empty interval of slice orders, the exact terminal exponent and absence of grandchildren. The analytic derivation of the similarity equations and these first-face data is given above.
* `CubicKP` checks the specialization, Bézout identity and evaluation at the center, successive substitutions, normalization, limits and common-root pattern for $B=k+1$ at arbitrary $k$. The identification of those charts with Newton edges is by the simple-root argument above. The PDE residuals are symbolic Python checks. No formal construction of a Puiseux field or formal PDE solver is assumed.

The [audit](lean.txt) covers 28 new theorems and 49 dependencies with standard Lean axioms. Reproduce on CPU with the [pinned Lake project](../lakefile.toml) and [Python dependencies](../requirements.txt). From `outputs/` run

```sh
python physical/collisions.py
python -m pytest -q
lake build Physical Waves
lake env python physical/verify_physical.py
```

The verifier builds the five modules in a fresh directory and checks the axioms of each named theorem. Add `--single` for a faster combined compilation. The audit records normalized source hashes.
