# Proof and scope of the resolution certificate

## Inputs

Consider a generically coprime rational pair $[P:Q]$ of degree $D$ with complex coefficients meromorphic in a common parameter $t=s^{1/M}$ near zero. Take $t$ real and positive for the analytic limits. Clear negative parameter powers and divide by the common parameter power so the starting specialization is nonzero. In the first jet of $\psi=g/f$ the pair before generic reduction is $[fg:fg_x-gf_x]$. The measure is positive projected curvature divided by $2\pi$ in a fixed Hermitian metric, with the convention of [03](../newton/THEOREM.md).

Fix a common zero of the specialization of multiplicity $d>0$ in either local coordinate. Translate it to zero. A sufficient input certificate is
$$
 U P+V Q=t^B
$$
with integral coefficient germs for $U,V$. Generic coprimality gives a polynomial identity over the field of fractions. Clearing poles yields such a certificate. At infinity first reverse the two polynomials to the common degree $D$. The two coordinates can have different bounds. Only the maximum is needed if using a single $B$.

The exact combinatorial theorem needs even less. At every finite Puiseux translation of the center, some nonzero coefficient of the translated **constant** pair must have order at most $B$. This is `Series.Cap`. Evaluation of the displayed identity gives this property. The proof in `bezout_order` uses divisibility in a domain by powers of a nonunit. After ramifying by $e$, a common divisor $z^k$ of the two evaluated constants must divide $z^{e B}$, so $k\le eB$. These inputs do not specify any edges, depth or termination. The formal series part only uses the coefficient lattice. Convergence is needed to interpret the boundary integrals.

## Why the bound is linear

Measure all exponents in units of $t$. A state is a translated pair, the previous absolute scale $r$, incoming multiplicity $m$, unscaled coefficient order $A$ at index $m$, and a denominator $e$ for the **center**. Write $\nu_j$ for the joint order at index $j$. The previous lowest weight is $A+mr$. At that weight the least surviving index is $m$. The next scale is
$$
 b=\min_{j<m}\frac{\nu_j-A}{m-j}>r,\qquad A+mb\le\nu_0\le B .
$$
Zero coefficient pairs are omitted. The next face has highest index $m$ and another index below $m$. The recursion specializes the full translated series, divides by the face gcd only to determine the smooth contribution, then translates the **full** series for each common root.

Let $q$ be the least positive integer for which $e q b$ is integral. Two supported indices have difference divisible by $q$, so in particular their gap is at least $q$. A lower term ties, hence $q\le m$ and $e m b\ge1$.

* If the next common root is nonzero and has order $n$, then $qn\le m$. For the proof choose a degree-$m$ coordinate $p$. Apply $p\mapsto Xp'-m p$. The leading term vanishes, the new support is a subset of the old one and the multiplicity drops by at most one. The result cannot vanish identically since a nonzero monomial has no nonzero root. Induction proves the inequality. The new center denominator can be $f=e q$, with $f n\le e m$.
* At a zero root the center is unchanged, so $f=e$. A supported lower term at some $j\ge n$ gives $e(m-n)b\ge1$. This case is why simply counting every radius as a center coordinate can overestimate ramification.
* At a terminal face one can use $n=1$ and $f=e q$ for the final inequality. This is a bookkeeping step only.

After $h$ completed zooms, the invariant `Credit` is
$$
 em\le d,\qquad 0\le k\le er,\qquad h+d\le dA+m+k
$$
for some integer $k$. Initially $h=k=A=r=0$, $m=d$, $e=1$. At a step use $A'=A+(m-n)b$. When $fb$ is an integer, $fb>k$, so increase $k$ by one. The other cost is paid by $db\ge1$. On a zero-center step one may keep $k$ fixed since $d(m-n)b\ge m$ and $n\ge1$. These are the two cases of `advance`. Applying the terminal inequality at **every** admissible next face yields
$$
 h+1+d\le d(A+mb)+1\le dB+1 .
$$
Thus the number of zooms starting in this hole is at most **$1+d(B-1)$**. The original sphere is level zero. The bound counts bridges, including repeated changes of center with no reduced flux. It is a path bound, independent of how many conjugate branches are present. The previous $B_{\!s} M D!$ estimate uses $B_{\!s}$ in $s$ units. Convert units before comparing.

## Sharpness

For every $d\ge1$, $B=k+1\ge1$ take
$$
 [x^d-t(1+x)^d:t^{k+1}],\qquad t=z^d .
$$
The second coordinate gives a Bézout certificate immediately. The root $x=z/(1-z)$ of the first coordinate shows that a smaller integral exponent would be impossible. For the branch with leading center coefficient 1 use
$$
 x=\sum_{j=1}^{i}z^j+z^{i+1}w,\qquad i=0,\ldots,dk .
$$
After division by $z^{d+i}$ the initial pair is
$$
 \left(
 \begin{cases}
 w^d-1 & i=0,\\
 d(w-1)&i>0 ,
 \end{cases}\quad
 \mathbf 1_{i=dk}
 \right).
$$
For example the factor $x-z(1+x)$ is exactly $z^{i+1}(w-1-zw)$. The remaining factor follows from the difference of powers. The identities `Sharp.normalize` and `Sharp.at_zero` check these formulas for arbitrary integers. At each nonterminal chart the common root 1 is simple and the next initial form has a nonzero constant coefficient. Hence these are consecutive first ties. At the last chart the map is nonconstant without holes. This is $dk+1$ zooms, attaining the bound. There is no bound in terms of degree alone even for $d=1$. These extremizers are rational projective pairs. The experiment does not assert that the bound is attained inside every integrable hierarchy.

## Completeness

The formal array `Series.c j u` stores the coefficient pair of $x^j t^u$, with finite spatial degree. A slice at radius exponent $b$ and weight $u$ collects $[t^u]F(t,t^b X)$. Translation by $a t^b$ applies polynomial Taylor translation to **each** slice. This identity is used to derive the next pivot from the root multiplicity of the gcd. It also proves that a translation keeping the center fixed has no lattice cost. Existence of the table of leading orders follows from well-ordering of the nonnegative integers after multiplying by $e$.

The well-founded relation uses a strictly decreasing natural number $dB+1-(h+d)$. The tree returned by `State.resolve` has a child for every distinct common root. The total reduced degree is proved by induction on the generated tree, including zero-degree faces. The sum of the multiplicities is the degree of the gcd over $\mathbb C$. At the starting sphere the reversed chart accounts for the deficit $D-\max(\deg P_0,\deg Q_0)$.

There is a separate completeness statement for possible centers. In `State.exhaustive` the candidate zoom consists of a finite increasing list of nonzero center terms and a final rational exponent. Its initial pair may be unreduced. A smaller exponent than the next edge sees only a monomial vector. A displaced center there is regular. Every deeper zoom at a regular point has constant reduction. At an edge a deeper nonconstant zoom must enter one of the actual common roots, including possibly zero. Well-founded induction locates the candidate face in the generated hierarchy. For a Puiseux center only the finitely many terms below the target exponent are needed. An equality term gives a fixed translation of the final coordinate, and higher terms vanish in that coordinate.

## Flux between scales

The analytic part uses the disk identity of [Hierarchy.lean](../Hierarchy.lean). For a holomorphic column $F=(P,Q)$ with no simultaneous zero in the disk, the flux in turns equals the circle mean of
$$
 \frac{\Re\langle F, (x-c)F_x\rangle}{\|F\|^2}.
$$
This follows by integrating the polar divergence. The positive area density is $|PQ'-QP'|^2/(\pi\|F\|^4)$ in a complex coordinate. The Euclidean real dot product in Lean implements the real part. Generic cancellation before applying this identity is essential.

At a generated edge clear denominators again, using $t=z^N$, with the parent as unit spatial scale. Let $L=N(b-r)>0$. In these units write the polynomial as $\sum z^{v_j}c_j(z) x^j$ with $v_m=0$, $c_m(0)\ne0$, $v_j+Lj\ge Lm$. The construction `State.has_rates` derives integer weights and this inequality from the formal series. The analytic input is a continuous coefficient unit for each supported index with the prescribed initial value. For an actual convergent Puiseux pair these are the original coefficient germs after removing their powers. They can be extended continuously beyond a small real interval by holding their endpoints fixed.

On a circle of radius $R$, divide both columns by $R^m$. The terms with $j<m$ have scalar factors
$$
 z^{v_j-L(m-j)} (z^L/R)^{m-j},
$$
and the others have factors $z^{v_j}R^{j-m}$. Regard $z,R,q=z^L/R$ as independent small variables. At the origin only the $m$th term survives. The Euler column is then $m$ times the value column. Uniform boundary nonvanishing follows by compactness. The limiting boundary flux is $m$ along every approach, including radii that are not powers. `Edge.raw_eq` checks the scalar cancellation on $qR=z^L$.

Choose two cuts on every edge with $0<R_{\rm in}\le R_{\rm out}$, $R_{\rm out}\to0$ and $z^L/R_{\rm in}\to0$. Both fluxes approach $m$. Subtract **outer** child disks from the **inner** incoming disk. Thus the entire intervening annulus on each edge is omitted. `State.core_limit` gives the reduced degree of each remaining region. `State.capture_limit` adds them on the actual recursion, and `State.no_escape` squeezes any nonnegative part of the omitted flux to zero. The difference between two cuts can be taken across any admissible gap, however slowly the cuts approach their endpoints. At finite parameter these annuli generally carry positive mass.

For the geometric interpretation, sibling disks are disjoint and child disks are nested eventually because there are finitely many distinct centers at each node and the cuts separate scales. All disks must use the same positive projected measure. The formal integral results are expressed as boundary fluxes, polar identities and inequalities on nonnegative submass. They do not implement a general-purpose geometric measure library or derive holomorphicity from a KP PDE. The classification of exact symbolic zooms concerns Puiseux centers. The uniform annular estimate also covers non-Puiseux moving radii. No new conclusion about intrinsic Lax holonomy follows.
