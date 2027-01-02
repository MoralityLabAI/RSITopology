# Five has a nonattained supremum on regular arcs

Use the [small-weight hypotheses](SMALL.md), including the least integral Bézout exponent. For each integer $q\ge3$ this construction fixes one polynomial KP field. Its rate is at least $(3q-1/2)/(2q+4)$. The field stays fixed as the cost tends to infinity. Taking the supremum of these rates over the fields shows that **$3/2$ is sharp**. Every individual regular-arc rate is strictly smaller.

## Construction

Let $H_j=e^{yD^2+tD^3}x^j$ and define
$$
 p=H_2+H_3,\qquad F=p(x,-y,t),\quad
 w=p_x+\epsilon\,\frac{(-6)^q q!}{(3q)!}H_{3q}.
$$
Use the binary primitive
$$
 A_x=2wF,\quad A_y=2(w_xF-wF_x),\quad
 A_t=2(w_{xx}F-w_xF_x+wF_{xx}),\quad A(0,0,0)=0.
$$
The field is $2(\log F)_{xx}$ and the wave is $A/F$. These satisfy the equations by the free and adjoint heat identities, or by differentiating the three displayed equations and substituting. The primitive is compatible since $w_y=w_{xx}$, $F_y=-F_{xx}$ and both have third flow $D^3$. The two spatial orders at the origin are two and four. Take generic nonzero $\epsilon$. At zero times the large polynomial is $x^4(1+x)^2$ plus a constant multiple of
$x^{3q+3}(1/(3q+3)+x/(3q+4))$.
After removing the fourth power there is no fixed root of this pencil, so generic members have simple remote roots disjoint from those of $F$.

Take $h=z^2$, $t=-h/6$, and
$$
 y=-\frac{\epsilon}{12(q+1)}h^q+\kappa h^{q+1}.
$$
The unperturbed primitive at $y=0$ is $(x^2+x^3-h)^2$. Its two nearby centers have expansions $r_\pm=\pm z-z^2/2+O(z^3)$. The small roots of $F$ differ from $r_\pm$ by $O(z^{2q-1})$. The value of $A$ at the plus small root is
$$
 -\frac{4q\epsilon}{3(q+1)}z^{2q+3}+O(z^{2q+4}).
$$
To check the cancellation, the perturbing seed at $x=y=0$ is $h^q$ before multiplication by $\epsilon$. Its primitive at $x=y=0$ is $-2h^{q+1}/(3(q+1))$. Integration in $x$ adds $-4z^{2q+3}/3+O(z^{2q+4})$ at $r_+$. The transverse derivative of the unperturbed square there is $-8z^2-16z^3+O(z^4)$. The shift to the small root contributes only $O(z^{4q-2})$ and does not change the leading term. Conjugation gives the other sign.

The large roots in each triple lie on opposite sides of the small root to leading order. Their displacements have square asymptotic to $\epsilon q z^{2q+1}/(3(q+1))$ on the plus sheet. This uses $A_x=0$ and $A_{xx}/2\sim4z^2$ at that small root. Thus $\gamma=(2q+1)/4$ in $h$ units. All roots of $FA$ are simple and disjoint on the punctured arc.

## Costs and markers

Take $P=FA$, $Q=FA_x-AF_x$. In the integral quotient by $P$ the Lagrange inverse of $Q$ has denominators $\pm P'(\rho)^2$ at the roots $\rho$ of $P$. Their orders at the six small roots are $4\gamma+3$, so $B\le 2q+4$. There is equality. In the top coefficient the two triples add, since the fourth powers of their displacements have equal leading coefficients and the outside products are squared. Within a triple the signed weights sum to a nonzero multiple of $1/4-1+1/4$. This also works in the local quotient. The leading coefficient of $P$ is a unit.

In the coordinate divided by the within-triple separation, the derivative numerator has two simple limiting roots at $\pm i$. The value coordinate costs $\gamma$ more than this numerator. A root of the derivative thus continues as a common center to absolute exponent $2\gamma$, by the simple-root implicit function theorem. More explicitly the scaled $Q$ is a unit times the displacement from that root, and the correspondingly scaled $P$ is $h^\gamma$ times a unit there. This fixes the last chart even when some intermediate coefficients vanish.

The center has its half-integral and integral classes starting at $1/2$ and $1$. The other two classes start at $\gamma$ and $\gamma+1/2$. Indeed the first odd quarter class comes from the square root of the computed displacement square. Its next coefficient depends nontrivially on $\kappa$ because $A_y\sim-8z^2$. Corrections from variation of the scaled spatial factors have relative order at least $z^{2\gamma-1}$, strictly higher than $z$. Choose $\kappa$ away from the cancellation. Thus the [contact volume](FAN.md) is $6\gamma-2$. The resulting rate is at least $(3q-1/2)/(2q+4)$. Use $h\mapsto h^M$ for $M\equiv1\bmod 4$, followed by generic invertible reparametrization. If primitive inputs are required, perturb the transverse coordinate beyond every tested order by a term of degree coprime to $M$. This leaves the contact and the certificate unchanged. The [exact finite checks](triples.json) take $\epsilon=-3(q+1)/q,\ \kappa=1$. The $B$ entries here use the interpolation formula, while the chart data are computed independently by the recursion.

The independent [Sylvester tests](test_residuals08.py) also recover $B$ from the full affine pairs for all four recorded values of $q$.

## Why the rate cannot be attained in one fixed field

To approach $3/2$ in [the triple bound](SMALL.md#counting-at-the-first-ramification) one needs $\gamma/b\to\infty$, and the two critical directions must leave the half grid. Here $b$ is the first nonintegral center term, at which the two triples separate. In this case $\nu t<3b$ since the first scale had $Y=0,T\ne0$.

At either small root, the large polynomial has a nearby simple critical point in the $b$ chart. Its critical value has order $2\gamma+2b$ and its derivative in $y$ has order $2b$ by the nonzero transverse derivative in the quartic profile. These estimates follow by scaling the quartet or by local factorization at the close pair. Solve $A=A_x=0$ at fixed $t$ near that critical point, varying $x,y$. In original variables the Jacobian has determinant of order $4b$. For $\gamma/b$ large, Hensel lifting gives a solution with $y$ displacement of order exactly $2\gamma$. Indeed the initial right side is the critical value and zero. The first transverse correction has that order and all further corrections have strictly higher order by the inverse Jacobian bound. Equivalently this follows from Newton iteration in the Puiseux valuation ring.

The resulting two transverse coordinates are branches of the fixed plane discriminant in $y,t$. The discriminant is not identically zero by generic simplicity. Distinct branches over $t$ have finite mutual contact, hence contact $O(\nu t)$ after substitution, uniformly for this fixed field. The two coordinates, both within order $2\gamma$ of the original $y$, must therefore coincide eventually. Analytic continuation in $h$ swaps the two triples, so the common transverse value is invariant and has integral powers of $h$. It follows that $2\gamma$ is integral. The simple critical directions after the split now lie on the half grid since the preceding centers have denominator two and the initial roots are simple. Their tails remain on it. This contradicts the required quarter-grid count. Finiteness here is field-specific, with no uniform order bound across fields.
