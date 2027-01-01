# Rational KP examples and exact exponents

Use $u=2(\log f)_{xx}$, $w=2(\log f)_{xy}$ and the wave $\psi=1/f$. The jet is $[f:-f_x]$. For a polynomial seed $P$ use
$$
 f=\exp(-y\partial_x^2+t\partial_x^3)P .
$$
The series terminates. The relations $f_y=-f_{xx}$, $f_t=f_{xxx}$ suffice for the bilinear identity, $4u_t=6uu_x+u_{xxx}+3w_y$, $w_x=u_y$ and the two auxiliary wave equations in the [02 convention](../higher/EXAMPLES.md). The [exact generator](sharpness.py) verifies the cleared numerators in a polynomial ring on independent spatial derivatives of $f$. For degree at least two, $f_y/f$ is a nonconstant proper rational function, so $u_y$ is nonzero as a function. All examples are transverse KP solutions.

## 1. A single fixed quartic

Take $P=x^4$, hence $f=x^4-12yx^2+24tx+12y^2$. The collision at the origin has $d=3$. On $y=t=h$, the first face occurs at $1/3$ with derivative polynomial $-4(Z^3+6)$. At any root the next value polynomial $Z^4+24Z$ is nonzero. The three simple branches terminate at $2/3$. The largest cost is $4/3$, the least Bézout exponent is $2$ by the [cofactor check](sharpness.json), and $H=2$ attains the new bound.

### Unbounded depth in this same field

Let $L\ge5$ be integral and choose
$$
 a=\frac h{1-h},\qquad \beta=\frac{\sqrt2-1}{2},\qquad
 Y=\beta+a^{L-4},\qquad y=a^2Y,\qquad t=a^3(Y-1/6).
$$
The arc has coprime orders $2,3$. Both the field and its auxiliary wave stay fixed. With $x=aX$ the pair is $(a^4 W,a^3 q)$, where
$$
 W=X^4-12YX^2+24(Y-1/6)X+12Y^2,\qquad
 q=-4(X-1)(X^2+X+1-6Y).
$$
At $\beta$ the three critical points are distinct. Only $1$ is a root of $W$, of order two. Since $W(1,Y)=3(4Y^2+4Y-1)$, the critical value $f(a)$ has order $L$. The two poles near $a$ separate at order $(L-2)/2$ in $x$, while the other two scale as $h$. All become simple for small nonzero $h$.

The first edge at exponent $1$ has three simple holes, of which the two away from $1$ terminate at exponent $2$. In the remaining branch set $x=h+\cdots+h^{j-1}+h^j v$ for $2\le j\le L-2$. Then $X=1+h^{j-1}((1-h)v-1)$. Dividing by $h^{j+2}$ gives the limiting pair
$$
 \big((12+24\beta)\mathbf1_{j=L-2},\ -12(1-2\beta)(v-1)\big).
$$
The derivative vanishes to the stated order and the variation of $f$ away from $a$ has order at least $2j+2$. Each simple shared root forces the next translation. **$H=L-2$**, with one terminal turn on each of the three branches.

For the least exponent, invert $W$ modulo $q$. The degree-two interpolating inverse has one value of order $-(L-4)$ at $1$ and two unit values at the other roots. Its quadratic coefficient has order exactly $-(L-4)$ because the interpolation nodes remain distinct. Substituting $X=x/a$ and multiplying by $a^{-4}$ gives order $-(L+2)$ for the top coefficient of the inverse of $f$ modulo $-f_x$. Since the latter polynomial has unit leading coefficient, integral reduction preserves any Bézout identity. The inverse therefore forces and attains **$B=L+2$**. The receipts check both cofactors symbolically in $Y$ and the successive charts at $L=5,7,11$.

## 2. Optimal growth rate when solution coefficients may vary

The following family is parameterized in the space of solutions. Each $h$ specifies a genuine KP field via the finite exponential above, and the collision is sampled at $y=t=0$. The KP equations differentiate at **fixed** $h$. This construction makes no assertion of optimal growth along space-time arcs in one fixed field.

For any $d\ge3$, put $K=\lfloor(d+1)/2\rfloor$, $r=d+1-2K\in\{0,1\}$. Choose $\ell\ge1$, $L=\ell+2$ and set
$$
 F=x^K-h(1+x)^K,\quad R=F^2+h^L,\quad
 P=x^rR,\qquad Q=-P'.
$$
The seed has degree $d+1$ and unit leading coefficient. At $h=0$ it reduces to $x^{d+1}$. For small nonzero $h$ there are $K$ pairs of simple poles, plus the isolated simple root $0$ when $r=1$. Indeed $F=\pm i h^{L/2}$ and $F'=0$ cannot hold together. At roots of $F'$ tending to zero we have $F=-h(1+x)^{K-1}$ of order one. The two sign choices near each direction $x/h^{1/K}\to\alpha$, $\alpha^K=1$, have separation order $L/2-(K-1)/K$ in $h$. The input is primitive because the coefficient of $x^{K+r}$ contains a nonzero linear term in $h$.

### Counting the chain

Write $z^K=h$. At the first edge $x=zv$ the value coordinate drops out. The leading derivative polynomial is
$$
 \begin{cases}
 -2K v^{K-1}(v^K-1),&r=0,\\
 -(v^K-1)((2K+1)v^K-1),&r=1.
 \end{cases}
$$
The $K$ roots of $v^K=1$ are simple. Conjugation relates them. Follow $1$, using the successive centers
$$
 x=z+\cdots+z^{j-1}+z^j v,\qquad i=j-1.
$$
The exact root $z/(1-z)$ of $F$ has every coefficient equal to one. For $i>0$, $F/z^{K+i}\to K(v-1)$. To keep both parities in a single calculation, use
$$
 x^{1-r}(P,Q)=(xR,-rR-2K F(F+hp)),\qquad p=(1+x)^{K-1}.
$$
Here $xF'=K(F+hp)$. Near direction $1$, $x/z$ is a unit. The common factor contributes one known power of $z$ for $r=0$ and has no effect on the reduced local chart.

For $1\le i\le K\ell$ divide the displayed pair by $z^{2K+i}$. The limit is
$$
 (0,-r\mathbf1_{i=K\ell}-2K^2(v-1)).
$$
At the last such index, the center becomes $v_*=1-r/(2K^2)\ne0$. Substitute $v=v_*+zw$ and divide by one more $z$. The limit is $(1,C-2K^2w)$ for a finite constant $C$. The nonzero center at each step gives a tie at the next grid position with no possible intervening term. All these incoming weights after the first edge are one. There are $K\ell+2$ edges through the terminal chart.

For $r=0$ the remaining first-face hole at zero has weight $K-1$. At exponent $1/(K-1)$ the term proportional to $h x^{K-1}$ ties with $P(0)$ of order two and the leading value is a unit after normalization. For $r=1$ the other $K$ simple holes have $(2K+1)v^K=1$. Their nonzero leading values force termination at exponent $2/K$. This gives **$H=K\ell+2$** for both parities. The chain has only one positive zoom on each long branch.

The highest cost is $L+r/K$. For odd $d$ the constant-pair valuation cap is precisely $L$. The root $F=0$ gives equality, and if $\nu R>L$, then $\nu F=L/2$, $\nu x=1/K$ and $\nu R'=L/2+(K-1)/K<L$. Thus the new bound with a valuation cap is attained at every $L\ge3$ for odd $d$ in this family. The following distinction matters for comparison with 05.

### The integral Bézout exponent

Let $C_0=h^\ell$, $D=p^2+C_0$, $T=pF+h C_0$ and $S=T+2K(hD+pF)$. The element $D$ is a unit at $(x,h)=(0,0)$, hence invertible modulo the seed over the integral coefficient ring. Indeed the seed has unit leading coefficient and reduces to $x^{d+1}$, so multiplication by $D$ on its finite free quotient has unit determinant.

* For $r=0$ the identity
$$
 2K(hD+pF)R + T x Q=2K h^{L+1}D
$$
gives $B\le L+1$. If $UR+VQ=h^L$, evaluation at a root of $F$ forces $U=1$ there. At a root of $F'$ it forces $U\to0$ since $R$ has order two there. Both tend to the same point, contradicting integrality. Thus $B=L+1$.
* For $r=1$, $Q=-R-2K F(F+hp)$. We have $TQ+SR=2K h^{L+1}D$. To get a cofactor of $xR$, set $\rho=(1-(1+2K)C_0)/(1+C_0)$. Then
$$
 (hS-\rho Q)R + (hT+\rho R)Q=2K h^{L+2}D .
$$
The first coefficient vanishes at $x=0$, giving divisibility by $x$. For minimality, a witness at exponent $L+1$ would have its $Q$-cofactor congruent to $T/(2K D)$ modulo $R$. This follows by inverting $Q$ in the generic quotient and using integral reduction by the unit-leading $R$. At $x=0$ this representative has order one. Any integral change by a multiple of $R$ has order at least two there. Yet $Q(0)=-h^2(1+C_0)$ requires order $L-1\ge2$. Thus $B=L+2$.

Combining these facts gives
$$
 \boxed{B=\ell+3+r,\qquad H=K\ell+2,\qquad
 H=2+K(B-2)-K(1+r).}
$$
For each fixed $d$, no smaller coefficient of $B$ works in any affine upper bound with an intercept depending only on $d$ when KP solution parameters may vary. These examples leave an additive gap for the least integral Bézout exponent. The gap is independent of $\ell$.

### A one-edge control

For any $d$ take the seed $x^{d+1}-h$. The derivative gives $x^d$ up to a scalar. One linear combination gives $h$, so $B=H=1$. This explains the trivial equality case in the varying-solution class.
