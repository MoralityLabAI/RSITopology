# Half the divisor budget controls depth

Use the [04 tree](../resolution/PROOF.md) with integral input parameter $h$ and the [05 hypotheses](../physical/PROOF.md) on a finite first-jet hole. Work in characteristic zero. Use distinct Puiseux divisor points on a finite common cover, a regular background and a generically reduced primitive pair. In particular a common factor in the raw coordinates must be removed **before** taking the collision slice. Write $d$ for the common order at specialization. The initial sphere has depth zero. Every edge counts, including a translation with constant reduced map.

Fix any target edge reached from this hole. Let $H$ be its depth and $u$ its normalization order, measured from the original pair. Let $B$ be a positive integer bounding the order of the constant pair at every finite translated center. An integral Bézout identity $UP+VQ=h^B$ suffices. Throughout, $\nu(h)=1$.

**Theorem.** There is an integer $1\le g\le K=\lfloor(d+1)/2\rfloor$ with
$$
 H+2(g-1)\le gB .
$$
In particular $H\le 2+K(B-2)$ for $B\ge2$. When $B=1$ the 04 bound already gives $H=1$. At $d\ge3,\ B\ge2$ the 05 estimate exceeds the new one by
$$
 (d-2)+(d-1-K)(B-2)>0.
$$

## 1. A local estimate for a large orbit

In the 05 factorization, up to a common unit,
$$
 P=\prod_{j=1}^N(x-a_j),\qquad
 Q=L P+\sum_j n_j\prod_{k\ne j}(x-a_k).
$$
Here $L$ is regular, $n_j$ are the nonzero signed orders of the wave and the $a_j$ are all distinct local zeros and poles specializing at zero. At specialization, $P$ has order $N$ while $Q$ has order $N-1$ if $\sum n_j\ne0$, and at least $N$ otherwise. Thus $N\le d+1$.

Suppose an edge at absolute exponent $b$ has cost $c$ and the new center denominator $f$ exceeds $K$. Its chosen center term is nonzero when entering this range for the first time. As in [05](../physical/PROOF.md), the truncation of any later center through $b$ has $f$ conjugates. Two distinct ones differ at order at most $b$. Each $a_j$ can lie at order **greater** than $b$ from at most one of them. Since $2f>d+1$, at least one of these disks contains at most one close point.

For a continuation $z$ of any conjugate center write
$$
 v_j=\nu(z-a_j),\qquad W=\sum_j\min(v_j,b).
$$
The new observation is $W\le c+b$. Indeed in $x=z+h^b Z$ the least coefficient valuation of $P$ is $W$. Each linear factor contributes its truncated order. The nonzero initial polynomials multiply without cancellation. Every summand in $Q$ has order at least $W-b$, since at most one factor is missing. The joint minimum is $c$, unchanged by conjugation or by a translation at scale $b$ or finer. A local common unit has order zero here.

Use the disk with at most one close point. With none, $P(z)$ has order $W$. With one, the corresponding residue summand in $Q(z)$ uniquely has lowest order $W-b$. This remains true at exact coincidence. The same constant-pair order holds on the original sheet by conjugation. The target edge starts at this translated center and its cost is no greater than the first nonzero constant-pair order. Consequently every edge **after** this transition satisfies
$$
 0<u-c\le b .
$$
This relative estimate replaces the coarser absolute cap $(d+1)b$ in 05. It also works when some divisor points separated much earlier.

## 2. The grid count before that transition

Before a zoom write $j$ for completed edges, $m$ for incoming weight, $e$ for the least denominator of the center terms already selected, $r$ for the previous exponent and $A$ for the unscaled order at index $m$. Initially $(j,m,e,r,A)=(0,d,1,0,0)$. The current edge has exponent $b>r$ and cost $c=A+mb$. A child of weight $n$ on grid $f=eq$ obeys
$$
 A'=A+(m-n)b,\qquad qn\le m,\qquad em\le d .
$$
Either $fb$ is integral or $f=e$ and $e(m-n)b\ge1$. These are the [05 least-denominator rules](../Physical.lean). They follow from spacing of supported indices on a face. On a zero-center step the denominator does not increase.

While $e\le K$, keep a nonnegative integer $k$ such that
$$
 k\le er,\qquad j+2(e-1)\le eA+k .
$$
Start with zero. On a step with $f\le K$ and integral $fb$, choose $k'=qk+1\le fb$ using $qk<fb$. Multiplying the old inequality by $q$, the remaining requirement is
$$
 2(q-1)\le(q-1)j+(m-n)fb .
$$
If $j\ge1$, then $m-n\ge(q-1)n\ge q-1$. If $j=0$, we have $m=d$, $q=f$, $2q\le d+1$. For $n=1$, $d-1\ge2(q-1)$. For $n\ge2$, $d-n\ge(q-1)n\ge2(q-1)$. In either case $fb\ge1$ suffices. For nonintegral $fb$ keep $k$ fixed and use the increase of at least one in $eA$. This proves the invariant including all zero-center steps.

If the target is reached before any large transition, the face tie gives some $1\le q\le m$ with $eqb$ integral. Thus $k<eb$ implies $k+1\le eqb\le emb$. It follows that $H+2(e-1)\le e(A+mb)\le eB$. Take $g=e$.

## 3. Why a larger grid cannot beat its parent

At the first transition $e\le K<f$, the child must have weight one since $fn\le em\le d<2f$. All later weights are one. The grid stays $f$ and all later edges require distinct grid positions. Since $fb$ is integral, the number of remaining edges is at most $f(u-c)$. The cost increments are exactly the differences of absolute exponents after the split.

Put $\Delta=u-c$. If the target follows the transition, the invariant and $k<eb$ give
$$
 H+2(e-1) \le j+1+f\Delta+2(e-1)
 <1+e(A+b)+f\Delta .
$$
By part 1 and $f\le em$,
$$
 (f-e)\Delta\le e(m-1)b .
$$
The right side of the strict bound is therefore at most $1+eu\le1+eB$. Integrality gives $H+2(e-1)\le eB$, again on the **parent** grid. This completes the proof.

## Machine-checked boundary

[OrbitDepth.lean](../OrbitDepth.lean) implements this proof for the actual `Resolution.State` recursion. `Supported` requests contact data only at the first crossing. In `Contacts` the field `gauss` expresses the local product estimate $W\le c+b$. The fields `product` and `residue` require a nonzero translated coefficient at the indicated order in the zero-close and one-close cases. Exact coincidence can be encoded by any finite value above $b$. The factorization and conjugation arguments giving these inputs are written mathematics.

Lean proves the counting argument, relative cost estimate, grid invariant, simple continuation bound and full recursion over reachable states. `effective_grid` gives the existential bound, `half_depth` the stated formula and `strict_depth` excludes equality with 05. These results require no assumption about the number of edges or the asymptotic distribution of flux.
