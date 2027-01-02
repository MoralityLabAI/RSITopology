# Exact thresholds for large individual splits

The coefficient here is the one in [09](README.md) for regular paths. The upper tests below apply **at any supported jump** along a branch. Write $e$ for the preceding denominator, $q$ for the factor gained and $a+n$ for the number of raw divisor points in its closed parent, as in [JUMPS](JUMPS.md).

1. For $q\ge32$, [SHEARS](SHEARS.md) proves $(q+4)(q+5)\le6(a+n)$. Both odd classes $q\equiv1,5\bmod 6$ attain equality with $e=1$, at $6(d+1)=(q+4)(q+5)$. In particular at these infinitely many $d$,
$$
   \rho_{d,\le1}=q,\qquad \rho_d\ge q .
$$
Here $\rho_{d,\le1}$ uses the restricted branch maximum. Even for unrestricted regular paths this identifies the largest possible **individual** jump factor at those orders.
2. For $q\ge96$, if $q$ is even **or** another supported jump follows on the branch, then
$$
   \boxed{e(q+10)(q+11)\le6e(a+n)\le 6(d+1).}
$$
Also $3\nmid q$ for cubic charts. This improves the earlier $q+7,q+8$ test for a subsequent jump. The proofs below do not bound the product of all factors by the largest one.

## Upper test

Apply the quadratic estimate of [QUADRATIC](QUADRATIC.md) if the dominant derivative is the second. Then $6(a+n)\ge 6(q+1)^2$ suffices. Otherwise take the cubic chart. Suppose $6(a+n)<(q+10)(q+11)$. Use [the narrowing argument](SHEARS.md#which-rows-can-move) with $p=3$. Strip the common initial string of consecutive leading degrees by differentiation. The larger set of highest degrees now has first missing indices $0,B,A$ in the three residue classes, with $0<B<A$, corresponding to $w,z,v$ in the shifted notation. In particular $A\le q+11$ and $B,A-B\le q+2$.

A lower term must come from the top chain to the bottom one by a drop of exactly $q$. There is at least one such term. Thus $A=q+3m$, $1\le m\le3$. The rows which can change have degrees $i_h=q+3h$ for $0\le h<m$, and in divided powers they are
$$
   X^{i_h}/i_h! + c\,X^{3h}/(3h)!.
$$
They all have the same $c\ne0$ by $D^3$ invariance and uniqueness of reduced echelon form. All other rows are monomials. The smaller space omits a terminal row of one of the two progressions since its highest degrees are closed under subtraction of three. The omitted degree was at least the length of the initial string. The smaller basis is a subset by the same narrowing argument. Thus it has the same form with either $m$ decreased by one or $B$ decreased by three. When $m=0$ its Wronskian is monomial. These descriptions only use the positive degrees below the first gaps. In particular the middle progression can be empty.

### The determinant computation

Apply the following calculation to each list separately. For the list $I$ put $P(Y)=\prod_{i\in I}(Y-i)$. The interpolation proof in [QUADRATIC](QUADRATIC.md#a-determinant-with-simple-zeros) gives the Wronskian divided by its leading monomial as $\det(1+cX^{-q}M)$ with
$$
 M_{hk}=\frac{i_h!}{(3h)!}\frac{P(3h)}{(3h-i_k)P'(i_k)} .
$$
All diagonal entries are nonzero. Put $d_h=M_{hh}/M_{00}$ and $u=cM_{00}X^{-q}$. The ratio $P(Y+3)/P(Y)=(Y+1)(Y+2)/[(Y+3-A)(Y+3-B)]$ and its values after cancelling common zeros give
$$
 d_0=1,\qquad
 \frac{d_i}{d_{i-1}}=
 \frac{(q+3i)(i-m)(q+3i-B)}{i(3i-q-3m)(3i-B)}.
$$
The Cauchy determinant formula on the principal minors now gives the following polynomial of degree $m$,
$$
 \sum_{J\subseteq\{0,\ldots,m-1\}} u^{|J|}
 \prod_{i\in J}d_i
 \prod_{\substack{i<j\\i,j\in J}}\frac{9(j-i)^2}{9(j-i)^2-q^2}.
$$
There is no ramification of $u$ at a finite nonzero $X$.

For $m=2$ the discriminant is
$$
 \frac{q^2((2B-q-6)^2-9)}{(B-3)^2(q^2-9)}.
$$
A repeated root requires $2B=q+3$ or $q+9$, hence $q$ odd.

For $m=3$ put $Z=(2B-q-9)/3$, an integer since $A$ and $B$ represent the two nonzero residues. The discriminant is
$$
 \frac{34012224q^6(-q+3Z+3)^2 T(q,Z)T(q,-Z)}
 {(q-6)^3(q-3)^4(q+3)^2(q+6)^5(q+3Z-3)^4(q+3Z+3)^6},
$$
where
$$
 T(q,Z)=-q^4+q^2(4Z^4-16Z^3+6Z^2+36Z+18)
         -117Z^4+468Z^3-378Z^2-324Z-81 .
$$
The linear factors are nonzero since $3\nmid q$. Modulo three, $T$ reduces to $-1+Z^4-Z^3$ for $q$ a unit, nonzero at all three residues. Thus the cubic has only simple roots. [The exact tests](test_threshold09.py) expand both discriminant identities and compare the coefficient formula with direct Wronskians. [KPThreshold.lean](../KPThreshold.lean) checks the arithmetic and implications of the discriminants.

### Returning to the path

Two simple Wronskian roots cannot coincide in a flag of adjacent dimensions, by the [vanishing order test](QUADRATIC.md#why-there-is-no-mixed-pair). Thus support requires at least one of the two lists to have $m=2$ with a double root, and $q$ must be odd. Each sign contributes at most two points at that location. A further supported split would require both counts to equal two. The last case in [SHEARS](SHEARS.md#which-rows-can-move) excludes this by the two quadratic polynomials in the half-turn chart. This proves the upper test.

## Equality witnesses

Use the [08 binary KP transform](../rates/SQUARES.md#square-identity-in-arbitrary-rank) with $H_a=\exp(yD^2+tD^3)x^a$. For $\ell\ge2$, $s=1,2$ choose the positive indices $a_i=3i+s$, $0\le i<\ell$. Put
$$
 R=\sum_i a_i,\quad M=a_{\ell-1},\quad A_0=M-3,\quad
 q=2M-3,\quad 3j=q+s .
$$
The letters $A_0,M$ now denote seed indices. Use $p_i=H_{a_i}$ except for
$$
 p_{\ell-1}=H_M+cH_{M+s}+\eta H_{M+2s}.
$$
Finite high heat tails will be added. Write $u_i=p_i'$, $v_i=p_i(x,-y,t)$, $D_0=\Omega(u,v)$ for the primitive matrix, $f=\det D_0$, and choose the wave numerator
$$
 g=L\operatorname{adj}(D_0)u
$$
for a constant row $L$. The wave equations hold by linearity in the components proved in 08. The tau on $y=0$ is the square of the Pfaffian described there.

### The moving sheets

The case $s=1$ uses the [earlier residue proof](../rates/SQUARES.md#why-no-residue-class-is-lost). Here are details for both families. On $y=0$ reduce the earlier indices to monomials at the terminal time as in 08. Up to a fixed nonzero factor the square root on this slice is $x^{R-M}$ times the reduced last seed. This also follows by the [Schur complement](COVERS.md#1-a-background-with-a-persistent-root). Each monomial $x^b$ of a last heat seed is multiplied by $\prod_{i<\ell-1}(b-a_i)/(b+a_i)$. Additional negative powers come from integration constants. For the middle term with index $n=M+s$, the reduced primitive column has constants
$$
   \frac{2(-1)^{i+s+1}a_i!\, n!}{(i+\lfloor n/3\rfloor+1)!}
       t^{i+\lfloor n/3\rfloor+1}.
$$
For $s=2$ the contributing term in $\Omega_t$ is $-2p_i''p_{\ell-1}'$ at zero. Integrating $(\tau-t)^i\tau^{\lfloor n/3\rfloor}$ gives the stated sign and factorials. For $s=1$ it is $2p_i'p_{\ell-1}''$. Each constant acquires a nonzero multiplier times $x^{-a_i}$ by the Cauchy inverse, as in COVERS. The other two indices have no such constants by homogeneity.

The $M$ term reduces to a nonzero monomial. For the $M+s$ term the highest time degree is $j$ at $x^{-A_0}$ with nonzero coefficient. Its degrees zero and one in time have nonzero coefficients as well. For $M+2s$ the highest time term is spatially constant with degree $\ell+s-1$. On $t=z^q$, $x=z^j X$, choose $c$ to place a simple root at $X=1$ at $z=0$. The equation for this sheet becomes
$$
 X^q=B_0(z^sX^3)+\eta z^U X^{q-M}D_1(z^sX^3),\qquad
 U=(\ell+s-1)q-jM=s(q-1)/2,
$$
where $B_0(0)=1$, $D_1(0)\ne0$, $\deg B_0=j$ and the top two coefficients are nonzero. The first exponent $j/q$ is in lowest terms. In particular there are $q$ conjugate simple sheets of the square root.

For $s=2$ one has $U=q-1$ and $j(q-M)=U+(\ell-2)q$. Lagrange inversion at $X=1$ gives coefficient
$$
 [\eta^a z^{aU}]X=
 \frac{D_1(0)^a}{qa}\binom{(1+a(q-M))/q-1}{a-1}
 \quad(a\ge1).
$$
It is nonzero when $q\nmid j+aU$. These indices hit every nonzero residue modulo $q$. For the remaining residue set $\eta=0$. Inversion in $z^2$ gives
$$
 [z^{2i}]X=\frac{[v^i]B_0(v)^{(1+3i)/q}}{1+3i}.
$$
At $i=j-1$ the exponent of $B_0$ is one, so its next-to-leading coefficient works and $j+2i=q$. Thus generic $\eta$ retains all classes. The modular arithmetic for the second family is in KPThreshold.lean.

### The component wave and all other roots

Finite high heat tails do not change these finite tests. At $t=1$ on the square slice take tails making the Pfaffian squarefree by [08's finite-dimensional avoidance argument](../rates/SQUARES.md#making-the-remaining-divisors-simple). Simultaneously avoid any common zero of all $p_i'$ by the same argument, since it is a codimension-$\ell$ condition on the first derivatives. The vector $G=\operatorname{adj}(D_0)u$ is nowhere zero. At invertible points this follows from $u\ne0$ and at the remaining points from the simple Pfaffian root identity of 08. A generic constant linear combination of its entries has only simple roots. Indeed $G,G'$ are independent away from finitely many points if the projective map is nonconstant, since some rational ratio has nonzero derivative. The two vanishing conditions on $L$ then have codimension two. Avoid the finitely many exceptional points and the zeros of the Pfaffian by hyperplane avoidance. In the constant case the vector has no common zero, so a generic combination is constant and nonzero.

At zero times, the leading matrix entries are $2a_i x^{a_i+a_k}/(a_i+a_k)$. The leading term of component $G_i$ has degree $2R-a_i-1$ with nonzero coefficient. In fact the coefficients of $D_0^{-1}u$ after removing the spatial powers solve $\sum_k 2b_k/(a_i+a_k)=1$. The rational function $1-\sum_k2b_k/(z+a_k)$ is the product $\prod_k(z-a_k)/(z+a_k)$, so each residue is nonzero. Choose $L$ with nonzero last entry. The same calculation at the distinct highest indices gives nonzero spatial leading coefficients independent of the times. One may impose all open conditions at once. At $t=1$ the nonvanishing of the discriminants and resultants proves generic squarefreeness and disjointness of the Pfaffian and $g$ on the slice.

Consequently the two spatial orders at specialization are $2R$ and $2R-M-1$. Their difference is nonzero. On the regular arcs $t=h,y=h^L$ with large integer exponent (here $L$ denotes the exponent), the reduced jet has
$$
 d=4R-M-2,\qquad 6(d+1)=(q+4)(q+5).
$$
The [contact and interpolation proof](../rates/WITNESSES.md#why-the-rate-is-three-on-these-paths) applies. The Pfaffian zeros split transversely since $f_y=-f_{xx}\ne0$ there over the parameter field. Each has one partner of contact $L/2+O(1)$, with all other contacts bounded, so $B\le L+O(1)$. Two independent pencil roots share the distinguished center through order at least $L-O(1)$ and keep every residue class. After generic invertible reparametrization this gives $H\ge qL-O(1)$ on the distinguished branch with one supported jump as in [JUMPS](JUMPS.md). The rank stays fixed as $L$ grows. At $q\ge32$ the earlier individual bound precludes any larger single factor, giving the claimed equality.

## Fully specified rational instances

[thresholds.json](thresholds.json) gives $c$ with $\eta=1$ for ten fields. For all these examples use $L_i=i+1$ in the wave row. Add to **every** $p_i$ the three terms
$$
 \sum_{k=0}^2\big((i+1)^{k+1}+k+1\big) H_{a_i+24+k}.
$$
In the rescaled Pfaffian their relative order is at least $8q-sR/3$ by weight. [thresholds.py](thresholds.py) checks that this exceeds the last coefficient needed, relative to $z^j$. The [modular check](modular_fields.py) evaluates both determinants at $t=1,y=0$ modulo $1000003$ and interpolates with the full spatial degree retained. It verifies that $\gcd(f,f_x)$ has half the degree of $f$ and is squarefree, and that $g$ is squarefree and coprime to $f$. These suffice in characteristic zero by the square identity and good reduction. The two largest ranks give $(d,q)=(259,35),(286,37),(344,41),(375,43)$.
