# Two conjugate chains in a fixed transverse KP solution

## Field, wave and paths

Use the conventions of [02](../higher/EXAMPLES.md). Define the following polynomials once, independently of every path parameter.
$$
 p=x^2(1+x)+6t,\quad D=p_x=2x+3x^2,\quad A=D_x=2+6x,\quad
 g=D+6y,\quad v=p-Ay,
$$
$$
 f=p^2+2y(Ap-D^2)-A^2y^2+24y^3.
$$
The field is $u=2(\log f)_{xx}$ with potential $w=2(\log f)_{xy}$, wave $\psi=g/f$ and fixed jet $[P:Q]=[fg:Af-2g^2v]$. The [exact check](witness.py) gives
$$
 f_x=2gv,\quad f_y=2(g_xv-gv_x),\quad
 f_t=2(g_{xx}v-g_xv_x+gv_{xx}).
$$
It also clears denominators in the KP bilinear equation, $4u_t=6uu_x+u_{xxx}+3w_y$, $w_x=u_y$ and both auxiliary wave equations. All residuals vanish in $\mathbb Q[x,y,t]$, and $u_{yy}$ is nonzero as a rational function. This direct verification is independent of any hierarchy classification.

The design uses a square on $y=0$, inspired by the odd-time restriction in [van de Leur's work on BKP squares](https://arxiv.org/abs/2103.16290). The identities here suffice without assuming a BKP reduction. The purpose of the square is to keep two pairs of poles very close while their centers move on conjugate sheets.

At the origin $f$ has order four in $x$ and $g$ has order one. The specialized jet has common factor $x^4(x+1)$ up to a scalar. Our hole is **only the one at zero**, of multiplicity $d=4$. On $y=0$ the square gives repeated roots, so that exact slice is not used as the generic input.

For any integer $L\ge2$ take
$$
 y=h^L,\qquad 6t=-4h(1-h)^2/(1+3h)^3,\qquad z^2=h .
$$
These are primitive space-time arcs since $t'(0)\ne0$. The uniformizer for all quoted orders and Bézout certificates is $h$. We use $z$ only for calculations on the cover. No time-dependent spatial translation is applied before Newton descent.

The roots of $p$ are
$$
 c(z)=\frac{2z(1-z)}{1+3z^2},\qquad c(-z),\qquad
 \frac{z^2-1}{1+3z^2}.
$$
Near $c(\pm z)$, $D\sim\pm4z$. Substitution $x=c(\pm z)+z^L s$ gives $f/(16z^{2L+2})\to s^2-2$ since $L>1$. At the third center the analogous normalization uses $D\to1$. Hence all six field poles are simple for sufficiently small nonzero $h$. Four collide at zero with within-pair separation of order $h^{L/2}$ and between-pair separation of order $h^{1/2}$. The roots of $g$ approach $0$ on scale $h^L$ and $-2/3$, so neither is a root of $f$. Both roots of $g$ are simple. Thus the jet is generically reduced and the Newton and residue rules of [06](../orbits/PROOF.md) apply.

## Exact Newton depth

The cancellation which permits the long chains is
$$
 Q=p(Ap-2D^2)+8yp+y^2(-A^3+24AD-72p+96Ay).
$$
At $x=zW$, $P/z^5\to 2W(W^2-4)^2$ and
$$
 Q/z^4\longrightarrow q(W)=(W^2-4)(-6W^2-8).
$$
This is the first edge. The degree-four coefficient remains live and a lower term ties, so no earlier edge was skipped. The four simple holes are $2,-2,\pm2i/\sqrt3$. The last two have nonzero next value coordinate, so the very next scale $z^2=h$ is terminal there. Each carries one turn.

Follow the sheet $2$. Write $c(z)=\sum_{j\ge1} a_jz^j$, so
$$
 a_1=2,\qquad a_2=-2,\qquad a_{j+2}=-3a_j .
$$
All coefficients are nonzero. At edge $j$ use $x=\sum_{i<j}a_i z^i+z^j W$. Then $x-c(z)=z^j(W-a_j+O(z))$. For $2\le j\le2L$, $p/z^{j+1}\to4(W-a_j)$. The exact normalized charts have limits
$$
 z^{-(j+3)}(P,Q)\ \longrightarrow\
 -128\left(\mathbf1_{j=2L},\,W-a_j\right).
$$
Indeed the dominant derivative term is $-2D^2p$, and the first value term is $-2yD^3$. At $p=0$ the derivative perturbation begins only at order $y^2$. The normalization and limits are proved for arbitrary indices in [FixedKP.lean](../FixedKP.lean).

Each intermediate common root is simple and nonzero. In the preceding coordinate the new substitution is $W=a_j+zW'$. The next possible grid point is exactly one power of $z$ later since the incoming weight is one and the grid is $1/2$ in $h$. Thus these are consecutive Newton edges. The last pair has degree one with no common root. Conjugation gives the second chain on the sheet $-2$. The fourfold hole has
$$
 \boxed{H=2L,\qquad \text{terminal exponents in }h:\ 1,1,L,L.}
$$
The total exclusive flux is four turns. The extra intermediate translations carry zero flux.

## Least integral Bézout exponent

We give the affine calculation, including the simultaneous hole at $-1$. The same exponent is forced locally by the cluster at zero. Let $U$ be the unique polynomial of degree below seven representing $P^{-1}$ modulo $Q$ over the coefficient field. Both leading coefficients are units, respectively $3$ and $-12$. Integral reduction shows that the least exponent $B$ with integral $U_0P+V_0Q=h^B$ is exactly the largest pole order of the coefficients of $U$. Once $h^BU$ is integral, division by the unit-leading $Q$ gives the integral complementary cofactor.

The four small roots of $Q$ lift the distinct roots of $q$ by the implicit function theorem. At the two distinguished roots $\rho_\pm$,
$$
 Q_x(\rho_\pm)/z^3\to\mp128,\qquad
 P(\rho_\pm)/z^{2L+3}\to\mp128 .
$$
The first statement follows by differentiating the scaled face. The second follows by lifting the simple zero of the last derivative chart, whose value coordinate is constant. On the two other small roots the orders of $Q_x,P$ in $z$ are $3,5$. The remaining roots lift the three distinct roots of $(x+1)(6x^2+8x+3)$. Their derivative is a unit, and their value coordinate is a unit except near $-1$, where it has order $2L$ in $z$. At this last root the derivative cancellation above shifts the simple root of $p$ by $O(y^2)$, while $P$ starts with $-2yD^3$.

Lagrange interpolation gives
$$
 U(X)=\sum_{Q(\rho)=0}\frac{Q(X)/(X-\rho)}{P(\rho)Q_x(\rho)} .
$$
All numerators have integral coefficients on the cover. After multiplication by $z^{2L+6}$ only the two distinguished terms contribute to the leading coefficient in the limit. They **add** since both signs reverse together:
$$
 \lim_{z\to0}z^{2L+6}[X^6]U
 =-12\left(\frac1{128^2}+\frac1{128^2}\right)=-\frac3{2048}.
$$
Thus $B=L+3$. For the local quotient by the four-root factor of $Q$, the same computation uses a unit in place of the remote cubic factor and again gives a nonzero leading coefficient. The exponent does not come from a remote collision. The top normalization cost on the two chains is only $L+3/2$. Equating this cost to the least Bézout exponent would give the wrong intercept.

Finally,
$$
 \boxed{H=2B-6,\qquad H/B\longrightarrow2=\lfloor(4+1)/2\rfloor.}
$$
The [06 ceiling](../orbits/README.md) is $2B-2$ at this multiplicity. Attainment is asymptotic, with a deficit of four edges. Keeping the same field and the same wave is essential to this example.

## Independent finite calculation

The [receipt generator](witness.py) uses the exact [03 tree](../newton/polygon.py). It clears the parameter denominator by a unit. Separately, it constructs the integral Sylvester map for cofactors of degrees below seven and eight, reduced modulo $h^N$ with $N=L+5$. It appends the constant right sides $h^{N-1},\ldots,1$ and computes a fraction-free echelon form over the integers. After the first inconsistent right side, any lower soluble power modulo the earlier columns would also put that inconsistent power in the image by multiplication by $h$. Equivalently the intersection of the image with the constant column ring is an ideal of $\mathbb Q[h]/(h^N)$, hence a final segment of powers.

Membership of $h^j$ for $j<N$ in this truncated image already proves exact membership over the integral germs. The lifted error is $h^N E(x,h)$, and $1+h^{N-j}E$ is invertible modulo $Q$ by unit reduction at $h=0$ on the finite free quotient. Nonmembership gives an immediate obstruction. The [records](witness.json) include rank, precision and obstructed powers. Each edge records path identifier, exponent, incoming weight, orbit size and exclusive flux. A separate linear-time arc is retained as a control.
