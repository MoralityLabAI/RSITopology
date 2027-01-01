# A stronger bound for finite holes of first jets

Let $h$ be the input uniformizer. Consider a nonconstant rational wave in $x$ with meromorphic parameter dependence. Translate a fixed finite collision point to zero. Assume that the distinct local zeros and poles admit Puiseux expansions on a common finite cover. Only their factorization on this cover is needed. A regular background in the logarithmic derivative is harmless.

Use a generically reduced primitive pair with $Q/P=\partial_x\log\psi$, integral in $h$. Let $d\ge2$ be the common order at specialization. Under the [04 valuation cap](../resolution/PROOF.md) $B$, every path starting in this hole satisfies
$$
 \boxed{H\le1+(d-1)(B-1).}
$$
Count every Newton zoom. Neither the sign of a wave residue nor the number of positive-flux edges enters the proof.

## 1. Why a full orbit limits the remaining cost

Let $a_i(h)$ be the $N$ **distinct** generic local divisor points tending to zero, with signed orders $n_i\in\mathbb Z\setminus\{0\}$. Up to a common local analytic unit,
$$
 P=\prod_i(x-a_i),\qquad
 Q=L_0 P+\sum_i n_i\prod_{j\ne i}(x-a_j).
$$
Here $L_0$ collects the logarithmic derivatives of the unit and remote factors. Each $a_i$ contributes a simple pole of $Q/P$ even if the wave there has high multiplicity. This gives the product description after generic reduction. If $\sum n_i\ne0$, the specialized pair has orders $N,N-1$. Otherwise the minimum order is $N$. Either way $N\le d+1$.

An edge at absolute exponent $b$ appends a center term $c h^b$ for a nonzero chosen hole. Track the least common denominator of the exponents actually appended. When this first reaches $d$, take the center $z$ of **any** subsequent state, including the immediate child. Its truncation through $b$ has $d$ conjugates under $h^{1/D}\mapsto\zeta_D h^{1/D}$ on a common cover. Indeed a rotation fixes the truncation precisely when it fixes each nonzero term, whose exponents together have denominator $d$. Later terms have strictly larger exponent.

Choose one continuation per conjugate truncation. Between any two centers the order of the difference is at most $b$. A divisor point can be close to at most one center, where close means $\nu(z-a_i)>b$. There are fewer than $2d$ points. At some center at most one point is close.

* With none close, $P(z)$ has order $\sum_i\nu(z-a_i)\le Nb$.
* With just one close, say $a_j$, its residue term in $Q(z)$ has strictly smaller order than every other term. Its order is $\sum_{i\ne j}\nu(z-a_i)\le (N-1)b$. This also works at exact coincidence. Nonzero residues and regularity of the background matter here.

Conjugation preserves evaluation orders since the original coefficients have integral powers. Thus the original translated constant pair has a nonzero coefficient by order $(d+1)b$. The normalization cost of the edge at this descendant cannot exceed the first nonzero constant order. Consequently **every subsequent edge** has cost
$$
 u\le(d+1)b .
$$

In [Physical.lean](../Physical.lean), `Divisor` records the contact table and the two coefficient rules. An exact coincidence may use any finite entry greater than $b$. The lemmas `sparse_disk`, `contact_cap` and `cost_le` prove the estimate. The hypothesis `HasDivisor` asks for these data only at the first full-denominator transition. The local factorization and parameter-conjugation argument above supplies the analytic input.

## 2. Counting the edges

Fix a target edge anywhere in the tree, of cost $u\le B$. At a state up to and including the target, let $l$ count completed zooms, $m$ be the incoming weight, $r$ the previous exponent, $A$ the unscaled order of coefficient $m$, and $e$ the center denominator. Initially $(l,m,r,A,e)=(0,d,0,0,1)$. The current edge has exponent $b>r$, cost $A+mb$, and $db\ge1$. A transition to weight $n$ and denominator $f$ satisfies
$$
 A'=A+(m-n)b,\quad 1\le n\le m,\quad e\mid f,\quad fn\le em\le d.
$$
Either $fb$ is integral, or $f=e$ and $e(m-n)b\ge1$. Indeed a nonzero child with denominator multiplier $q=f/e$ has supported indices spaced by $q$, so $qn\le m$ by [04 sparse multiplicity](../Resolution.lean). A zero child requires no new center term. Some supported $j$ satisfies $n\le j<m$, with $e(m-j)b$ a positive integer. The same lattice gives $eb$ integral for $m=1$. The lemmas `regrid`, `least_step` and `certify` derive these rules on the actual tree, including when 04 stored a nonminimal denominator.

Put $L=d-1$. While $e<d$, maintain an integer $0\le k\le er$ such that
$$
 l+d\le LA+m+k+\mathbf 1_{m=1}.
$$
Start with $k=0$. For $f<d$ and integral $fb$, increment $k$ by one, allowed since $k<fb$. Also $Lb\ge1$, covering the weight drop. In the remaining $f<d$ case keep $k$ fixed. Now $m>n$ and $L\ge e(m-1)$ give $L(m-n)b\ge m-1$. This covers $m-n+1$ for $n\ge2$ and the extra allowance covers $n=1$.

At the first transition with $e<d,\ f=d$, necessarily $n=1$, $m\ge2$ and $db$ is integral. Set $k'=db$. Switch to the strict invariant
$$
 l+d<dA+k+3-u.
$$
Indeed $k<eb$, $u\le(d+1)b$, and
$$
 (dm-d-1-e)b\ge d(m-2)b\ge m-2 .
$$
These inequalities and $A\ge0$ give $l+1+d<dA'+k'+3-u$. From then on $m=1$, $e=d$, $A$ stays fixed, and each step increments $k$ by one.

Finally take the target edge, so $H=l+1$, $u=A+mb$. For $e=d$, $k+1\le db$ in the strict invariant gives $H+d<Lu+3$. For $e<d,m=1$, $k+1\le eb\le Lb$ gives $H+d\le Lu+2$. For $e<d,m\ge2$ use $k<eb$ and $(Lm-e)b\ge d(m-2)b\ge m-2$, giving $H+d<Lu+3$. Since $H,d,L,B$ are integers, all cases give $H+d\le LB+2$. This is the claimed inequality, formalized as `Physical.all_paths`.

The gain over the general bound is at least $B-1$ edges for every multiple hole. For $d=1$ the counting argument fails at the pigeonhole step, since $2d=d+1$. The [fixed cubic KP wave](README.md) realizes this exception.
