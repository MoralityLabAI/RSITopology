# A fixed KP constraint on the number of conjugate pairs

Use [07's equations](../higher/EXAMPLES.md) at one fixed finite germ over $\mathbb C$. Take a monic polynomial KP tau $f$, polynomial numerator $g$, and rational wave $\psi=g/f$. Assume both spatial specializations are nonzero and use convergent integral arcs in $(y,t)$. A regular arc has generically simple, disjoint local divisors. Let $d$ be the order of the finite hole of the first jet, $N=d+1$, and count all [04 edges](../resolution/PROOF.md). Thus the number of local divisor points is at most $N$, with the possible saving of one when the total signed residue vanishes.

Define $R_0$ by the following **finite integer test**, with $1\le r\le\lfloor N/2\rfloor$.
$$
 R_0=\max\{r:(4r-N)_+^2\le c_r N\},\qquad
 c_r=\begin{cases}6&3\mid r,\\2&3\nmid r.\end{cases}
$$
Then on every regular arc, for either an integral valuation cap or a Bézout exponent $B$,
$$
 H\le d+1+R_0 B .
$$
One may also take the minimum with the [07 coefficient](../fixed/GAP.md) for $d\ne4$. In particular $R_0\le (N+\sqrt{6N})/4$. At $7\le d\le10$ the coefficient is three. This argument makes no use of any conjecture on the simplicity of nonzero Wronskian roots.

## 1. The field at the first space-time scale

Translate the fixed point to zero. Give $x,y,t$ weights $1,2,3$. The lowest part $F$ of $f$ has weight equal to its spatial order at the point. More precisely it is a nonzero multiple of a Wronskian of distinct heat polynomials
$$
 H_i=[z^i]\exp(Zz+Yz^2+Tz^3).
$$
Here is the justification, including why the Wronskian representation is available locally. For an input given by analytic free seeds the first paragraph below can be skipped.

Use [Shiota's monic extension and wave construction, theorem (1), equations (7)–(14)](https://arxiv.org/pdf/hep-th/9402021). On the simple-root set the normalized Baker wave is the free exponential times a rational function of the spectral parameter with a fixed monic denominator. Indeed the residue recursion is a geometric matrix series for the Moser matrix, whose characteristic polynomial is constant on the flows. Clearing that denominator gives a monic differential operator $K$ of order $\ell$ applied to the free exponential. Its coefficients are meromorphic and holomorphic off $f=0$ near the chosen point, by the tau derivative formula for the individual wave coefficients and the polynomial hierarchy extension. The subleading coefficient is a constant minus $f_x/f$. Comparing powers in the wave identities intertwines the free and dressed equations. At a regular spatial point nearby, the kernel is a rank $\ell$ analytic family of local ODE solutions. The free time operators $\partial_y-D^2,\partial_t-D^3$ preserve it and commute, so solving the compatible linear system on this bundle gives a basis of simultaneous free solutions. Each extends across the spatial disk including the collision. In fact the $2j$ and $2j+1$ spatial derivatives at the regular point are the $j$-th $y$ derivatives of the value and first derivative. Cauchy estimates give a bound $C^{j+1}j!$ on a smaller parameter disk, so the spatial series is entire there. Abel's identity now identifies the Wronskian with $f$ times a nonvanishing analytic factor, first at the regular point and then across the disk.

Row reduce the free seeds by constant operations at time zero so their first spatial orders are distinct $i_j$. Their free equations propagate the leading terms to nonzero multiples of $H_{i_j}$. The leading Wronskian has nonzero spatial top coefficient by the Vandermonde determinant. In particular it is nonzero for every fixed $Y,T$ as a polynomial in $Z$. Let $G$ be the first weighted part of $g$. The leading quotient $V=G/F$ satisfies the two wave equations on $F$, by taking lowest weights. Its value at $Y=T=0$ cannot vanish identically. The equations determine its entire Taylor series there from this value, over the rational function field in $Z$. Thus $G$ also has weight equal to its spatial order.

For the arc put $\sigma=\min(\nu y/2,\nu t/3)$ with the usual infinite order at zero. The limiting coordinates $Y,T$ at this scale are not both zero. At $x=h^\sigma Z$, all local roots of $f,g$ are accounted for with multiplicities by $F,G$ at these coordinates. This follows by convergence on compact circles and the degrees just proved.

## 2. A local indicial inequality

At any finite $Z_0$ write $n=\operatorname{ord}_{Z_0} F$, $a=\operatorname{ord}_{Z_0} G$, $k=a-n$. Put $U=2(\log F)_{ZZ}$ and $W=2(\log F)_{ZY}$. Homogeneity makes $V$ an eigenfunction of
$$
 L=ZD+2Y(D^2+U)+3T(D^3+\tfrac32 UD+\tfrac34(U_Z+W)),\qquad D=\partial_Z .
$$
If $T=0$, the indicial equation is $k(k-1)=2n$, or $k^2=a+n$.

If $T\ne0$, all three indicial exponents are integers. To see this use the monic Wronskian operator $K_0$ with the leading heat seeds as kernel. Homogeneity and Darboux intertwining give
$$
 K_0 (ZD+2YD^2+3TD^3)=(L+\ell)K_0.
$$
Equivalently take the leading spatial rescaling of the two time intertwining equations above, then commute the weighted Euler operator through $K_0$ of weight $-\ell$. At the fixed $Y,T$, take an echelon basis with distinct vanishing orders $I$ at $Z_0$. Since $ZD+2YD^2+3TD^3$ preserves the seed space, $i\in I,\ i\ge3$ implies $i-3\in I$. For $X=Z-Z_0$ the coefficient of $D^j$ in $K_0$ has order at least $j-\ell$, by its quotient of Wronskian minors. Its indicial polynomial is $P(v)=\prod_{i\in I}(v-i)$ by applying it to the echelon basis. The intertwining identity forces the scalar coefficient of $L$ to have pole order at most three, since a worse term would occur uncancelled on generic powers. After division by $3T$, the indicial polynomial $J$ satisfies
$$
 J(v-\ell)P(v)=v(v-1)(v-2)P(v-3).
$$
Cancellation in each of the three chains gives the three integral exponents, one per first missing index minus $\ell$. The coefficients of $v^2,v$ in $J(v)$ are $-3,2-3n$ because $U\sim-2n/X^2$ at a zero. Hence the roots $k,l,j$ sum to three and their squares sum to $6n+5$. Using $(l-j)^2\ge0$ yields $3k^2\le6(a+n)+1$. Integrality gives
$$
 \boxed{(a-n)^2\le2(a+n).}
$$
Both inequalities are symmetric in the two signs.

## 3. Counting leading locations

Consider the first jump to a center denominator $r>R_0$, at absolute exponent $b$. The $r$ conjugate truncations determine disjoint open disks of order greater than $b$. Counts of both signs agree across them. Suppose each contains two points of one sign, say that of $G$ after interchanging the labels if needed. Then $2r\le N$ and $b\ge\sigma$, since all the points agree through every earlier scale. At scale $\sigma$ the disks project to one orbit of $p$ locations, possibly just zero. A nonzero leading coefficient has orbit size the denominator of $\sigma$, which divides $r$. Thus $p\in\{1,2,3\}$, and $p=2$ requires $T=0$. The multiplicities $a,n$ agree at the locations. We have
$$
 2r\le pa,\quad p(a+n)\le N,\quad
 (4r-N)_+^2\le p^2(a-n)^2\le c_r N
$$
where the middle inequality for positive left side uses $4r-N\le p(a-n)$. This contradicts the test. Every disk therefore contains at most one point of each sign.

## 4. The rest of the tree

Use [06's notation and grid rules](../orbits/PROOF.md). Write $e$ for the incoming denominator, $c$ for the cost at the crossing and $n$ for the child weight, now independent of the leading-profile notation. The [07 mixed-pair argument](../fixed/GAP.md#4-from-mixed-pairs-to-the-lean-hypotheses) applies even if $n>2$. A selected disk containing both opposite residues cannot have weight one. Once weight one is entered, at most one close point remains. If that happens at $b'\ge b$, the truncated product order has increased by at most $2(b'-b)$ while the cost has increased by at least that much. Every later cost is at most the cost at the drop plus the **original** $b$. This also handles no close points and immediate entry to weight one.

Since $d\le4R_0$, $rn\le d$ gives $n\le3$. If entry is simple, the [07 simple-tail count](../FixedGap.lean) applies. Otherwise the denominator stays $r$ until a simple drop, because another multiplier of two retaining weight two would require incoming weight at least four. During this segment at weight $m$ keep
$$
 A\ge mb,\qquad j+m+rb/2\le d+k,\qquad k\le r\,b_{\rm prev},
$$
where $A$ is the intercept, $j$ the number of completed edges and $k$ an integer. At entry $e\le r/2$ and the parent weight is at least $2n$. These inequalities give both initial estimates from the pre-crossing count. A grid step increments $k$, an off-grid step drops weight, and $A$ never decreases.

At a drop to one at $b'$ with incoming weight $m$, the remaining cost $\Delta$ is at most $b$ and the final grid is at most $rm$. Thus
$$
 H\le d+1+rb'-rb/2+rm\Delta
 \le d+1+\tfrac r2(A+mb'+\Delta).
$$
The last step uses $A\ge mb$, $b'\ge b$, $m\ge2$ and $\Delta\le b$. Since $2r\le d\le4R_0$, the claim follows. Targets before the drop obey the same estimate directly. [OrbitRate.lean](../OrbitRate.lean) checks the indicial arithmetic, location bound, exclusion and this recursive argument on the 04 tree. The analytic ingredients are given above.

**Scope.** The bound uses simple, disjoint generic local divisors. A fixed exceptional curve can lower $d$ by generic reduction. Its arbitrarily ramified pullbacks must be treated separately by the [field-specific formula](FAN.md). If only primitive arcs are allowed, a fixed exceptional branch contributes just its normalization up to invertible reparametrization, with bounded $B$. There are finitely many such branches as in [07](../fixed/GAP.md#6-paths-contained-in-exceptional-curves).
