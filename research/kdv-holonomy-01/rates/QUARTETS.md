# The four-sheet obstruction and the second five-sheet example

For regular arcs the sharp coefficient is **three at 11, 12 and 13**, and **five at 17**. Here and throughout these are hole orders, not degrees of the global tau. The same tests improve the upper bounds at 15 and 16 to five and four respectively. The matching witnesses where claimed are in [WITNESSES](WITNESSES.md) and [SQUARES](SQUARES.md). The polynomial tests in this proof are reproduced by [test_quartets.py](test_quartets.py).

## A short list of first splits

Use the [indicial bound](BOUND.md) first. Suppose an orbit of $r$ disks at a first grid crossing contains two points of one sign per disk. Call that polynomial $A$, with spatial order $m\ge 2r$, and the other $F$, of order $n$. In the tests below $2r>d/2$, so $m>n$ and $m+n=d+1$. Reflect $y$ if necessary so that $A/F$ is the forward wave. Use the [joint flag reduction](SMALL.md#joint-flags), with small indices $I$ and added index $k$.

| $d$ | $r$ to test | Number of flags | Only surviving $(m,n; I;k)$ |
|---:|---:|---:|---|
| 11 | 4 | 12 | $8,4;\ (1,2,4);\ 7$ |
| 12 | 4 | 18 | $9,4;\ (1,4);\ 7$ |
| 13 | 4 | 26 | none |
| 15 | 6 | 12 | none |
| 16 | 6 | 19 | none |
| 16 | 5 | 41 | none |
| 17 | 6 | 30 | $12,6;\ (2,5);\ 8$ |

These counts use all partitions of $n$ for $0\le n\le d+1-2r$ with the added index missing. The exact tests are as follows.

* For $p=2,3$ dividing $r$, test a nonzero root of multiplicity at least $2r/p$ on the pure $p$-th time slice by squarefree decomposition.
* For one nonzero location set it to one by weighted scaling. The first $2r$ derivatives starting at zero generate the unit ideal in the two time coordinates.
* At the zero location take the gcd of the same derivatives for each of $Y=1$ and $T=1$. The only nonconstant answers are powers of $Y$ up to scalars when $T=1$, giving the three rows shown.

All surviving flags are closed under subtraction of three from indices at least three. At $Y=0$ all their large roots are at zero. Let $\beta>\sigma$ be the first scale at which these $m$ roots separate after centering at their analytic mean. As in [the smaller-scale argument](SMALL.md#a-smaller-scale-with-all-large-roots-retained), the limiting polynomials of the large space have the original highest degrees and form a $D^3$-invariant space. The small indices are always the lowest ones, so the corresponding subspace has those same degrees. Strip any common initial string. Constant spatial translation and monic echelon reduction give exactly the following possible bases. In each row the last vector is the added one.

$$
\begin{aligned}
8:\quad & X,\ X^2+a,\ X^4+c,\ X^7+b_0X^5+(35c+10b_0a)X^3+D_0,\\
9:\quad & X,\ X^4+aX^2+c,\ X^7+\tfrac72 aX^5+35cX^3+D_0 X^2+E_0,\\
12:\quad & X^2+a,\ X^5+b_0X^4+10aX^3+cX+D_0,\\
 & X^8+\tfrac85 b_0 X^7+28aX^6+14cX^4+56D_0 X^3+E_0X+F_0 .
\end{aligned}
$$

Indeed the order-one or order-two seed can be centered, and the third derivative of each later seed must be a linear combination of the earlier ones. Comparing coefficients after deleting pivot monomials gives these forms.

At this scale the $2r$ points in the disks project to one orbit. They occur with equal counts at the roots of $(X-g)^p-1$ after a common scaling, for some $p>1$ dividing $r$. The shift $g$ allows for the change of center. The monic Wronskian must therefore be
$$
 ((X-g)^p-1)^{2r/p}.
$$
For nine there is an additional singleton. Its factor must be $X+8g$ since the degree-eight coefficient vanishes. Here we must also test the possibility that the singleton alone separates, giving $(X-1)^8(X+8)$ after scaling.

The coefficient ideals over the rationals are all unit ideals except for eight at $p=2$. In that case the ideal forces
$$
 g=D_0=0,\qquad 6a=c+3,\qquad 2b_0=7c-39,\qquad 7c^2-18c-9=0 .
$$
The large polynomial is $(X^2-1)^4$ and the small one is $(X^2-1)(X^2-c/3)$. The two possible values $c=3,-3/7$ give different local weights.

## Four triples or four isolated pairs

Let $b>\beta$ be the four-sheet crossing exponent. The four pairs are conjugate, two in each quartet. The two pairs in either quartet separate at $b$, since their centers have the same truncation before the denominator first increases from two to four. Let $\gamma>b$ denote the common within-pair separation order.

The pivot indices at either quartet are read from the Taylor coefficient matrices of the two spaces at $X=\pm1$. The test computes both ranks for both signs.

| $c$ | Small indices | Large indices |
|---|---|---|
| $3$ | $0,2,3$ | $0,2,3,5$ |
| $-3/7$ | $0,1,3$ | $0,1,3,6$ |

Recenter at the mean of the four roots in the chosen quartet and zoom from $\beta$ to $b$. All four remain in this zoom. The large pivot minor at the quartet is a unit in the preceding chart and survives the additional rescaling by the same maximal-degree argument as before. The highest degrees of the limiting smaller space are a subset of those of the larger space, with sum at most the original small pivot sum. Thus the only choice is the lowest three indices. In particular all small roots of this quartet stay within the $b$ scale. The limiting spaces are again $D^3$ invariant. Indeed the center is a Puiseux germ of order at least $\sigma$, so the argument with $h\partial_h$ still gives the third derivative as the unique dominant term since $b>\sigma$.

When $c=3$, strip the common initial index. The pivot sets $1,2$ and $1,2,4$ are exactly [the quartic case](SMALL.md#why-a-same-sign-pair-cannot-be-isolated). Each small root follows a pair to its midpoint to leading order at $\gamma$, by the nonzero transverse multiplier there. The entry weight at $b$ is two. Each triple stays at weight two to the split, then has two simple critical directions. Apply [the triple count and divided difference](SMALL.md#counting-at-the-first-ramification) with the grid sizes doubled. At most $2b+O(d)$ edges precede the crossing, the four-grid segment has at most $4(\gamma-b)+O(1)$, and the final grid is at most eight with remaining cost at most $\gamma$. Thus
$$
 H\le 12\gamma-2b+O(d),\qquad B\ge 4\gamma.
$$
This gives the required rate three. It uses the integral Bézout exponent.

For the remainder take $c=-3/7$. The unique small root in a quartet cannot follow either pair beyond $b$ by conjugation. Its distance to both pairs therefore has order exactly $b$. The other three small roots are at order $\beta$ from the quartet.

## A nonzero residue at the two quartets

Write $x=x_0+\lambda X$ in the last chart with $\nu\lambda=\beta$. Away from the limiting roots, the transverse derivative satisfies
$$
 \lambda^2 A_y/A\longrightarrow -\frac{4(7c-9)}{3(X^2-1)^2}.
$$
To compute it, replace each seed by its second derivative in turn in the large Wronskian, add, and divide by the Wronskian. The scaled analytic seed limits give precisely this calculation, holding the chosen center, basis transformations and scale fixed during transverse differentiation. A common analytic unit contributes zero to the limit. The residue at $X=1$ is $(7c-9)/3$, nonzero since $(7c-9)^2=144$.

We claim
$$
 2\gamma\le11b.
$$
The generous factor here suffices for the depth estimate. Assume the reverse strict inequality. In each pair choose the nearby critical point $s$ of $A$ at fixed times. This exists by rescaling the pair, where the limit is a quadratic with a simple critical point. Put
$$
 v=A_{xx}(s),\quad u=A_{xxx}(s),\quad P=2b+4\beta,\quad D=y'(h)/t'(h).
$$
Local factorization gives $\nu v=P\le6b$, $\nu A(s)=2\gamma+P$ and $\nu F(s)=b+3\beta\le4b$. Also $\nu D>-\sigma$ since $\nu t=3\sigma$ and $\nu y>2\sigma$. All unscaled partial derivatives used below have nonnegative order. Write $O_\nu(q)$ for terms of order at least $q$.

At the critical point the transverse wave identity reads $(A_y-v)F=A(F_y+F_{xx})$. Differentiating the critical value along the arc loses at most $3\sigma$ upon division by $t'$. Consequently
$$
 A_y=v+O_\nu(2\gamma+P-4b),\qquad
 A_t=-D A_y+O_\nu(2\gamma+P-3\sigma).
$$
Differentiating bilinear KP for $A$ once in space and setting $A_x=0$ gives
$$
 6A_y A_{xy}=2vu+4v A_t+A(A_{xxxxx}-4A_{xxt}+3A_{xyy}).
$$
Since $A_y/v$ tends to one, the simple-pole coefficient of $A_y(x)/(A(x)-A(s))$ at $s$ is
$$
 \frac{2 A_{xy}}{v}-\frac{2 A_y u}{3v^2}
 =-\frac43D+o(1).
$$
Indeed the error terms involving $u$ have order at least $2\gamma-4b-P>0$, those from the value term at least $2\gamma-P$, and those from the differentiated critical value at least $2\gamma-3\sigma$.

On a sufficiently small circle of radius a constant times $|h|^b$ about $s$, both denominators $A(x)$ and $A(x)-A(s)$ have order $P+2b$ uniformly, by factorization and separation from the other pair. The latter has only its double zero there. Replacing the denominator by $A(x)$ changes the contour integral by order at least $2\gamma-P-3b>0$. Thus the sum of the actual residues for each pair is $-4D/3+o(1)$. In the $X$ chart the residue sum for the quartet is multiplied by $\lambda$, and so tends to zero. Uniform convergence on a circle about $X=1$ contradicts the nonzero residue computed above. This proves the claim.

## From the separation bound to depth

At the crossing, the product has truncated order $5b+7\beta$, so the joint cost $c_*$ is at least $4b$. The selected pair is isolated and of the same sign, hence the lowest derivative numerator has a simple zero there. No later grid change is possible. The remaining cost $\Delta$ is at most $2\gamma-b$ by [the truncated product bound](../orbits/PROOF.md#1-a-local-estimate-for-a-large-orbit). Up to $\gamma$ only the two close points can increase the truncated order, by at most $2(\gamma-b)$ in total. At that scale at most one point remains in the open disk. The preceding grid was at most two. Thus
$$
 H\le d+1+2b+4\Delta\le d+1+3(c_*+\Delta)\le d+1+3B,
$$
using $\Delta\le10b$. The other crossings are handled by [the general count](BOUND.md#4-the-rest-of-the-tree). That count works for $d\le4R+1$ since $r>R$ implies $4r>d$ and $2r\le d$ implies $r\le 2R$. [OrbitRate.lean](../OrbitRate.lean) includes the extra simple-child case, the nonzero residue arithmetic and the recursive estimate. The flag classifications and analytic residue argument above are separate from the Lean proof.
