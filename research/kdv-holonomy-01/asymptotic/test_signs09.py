"""Exact matrix and Wronskian checks for QUADRATIC.md."""
from itertools import combinations, product
from math import factorial as fac, prod

import sympy as S


s = S.Symbol("s")


def normalized(I, q):
    # Expand the Wronskian directly by rows in the divided power basis.
    def vandermonde(L):
        return S.Rational(prod(y-x for x,y in combinations(L,2)),prod(fac(x) for x in L))
    top = vandermonde(I)
    ret = 0
    for L in product(*[(i,) if i < q else (i,i-q) for i in I]):
        ret += vandermonde(L)/top * s**((sum(I)-sum(L))//q)
    return ret


def change(I, q):
    mod = [i for i in I if i>=q]
    def entry(h,k):
        b,i = mod[h]-q,mod[k]
        return S.Rational(fac(mod[h])*prod(b-x for x in I if x!=i),
                          fac(b)*prod(i-x for x in I if x!=i))
    return S.Matrix(len(mod),len(mod),entry)


def test_minors():
    for j in range(2,11):
        I = list(range(1,2*j,2))
        for q in range(j if j%2 else j+1,2*j,2):
            A = change(I,q)
            m = A.rows
            # det(I+sA) = sum_k (-s)^k [T^(m-k)] det(TI-A).
            assert normalized(I,q)==sum(c*(-s)**k for k,c in enumerate(A.charpoly().all_coeffs()))
            B = S.Matrix(m,m,lambda h,k:(-1)**((q-1)//2+h+k)*A[h,k])
            for r in range(1,m+1):
                for rows in combinations(range(m),r):
                    for cols in combinations(range(m),r):
                        assert (-1)**(r*(r-1)//2)*B.extract(rows,cols).det()>0


def test_cubic_progressions():
    for a in (1,2):
        for j in range(2,10):
            I = list(range(a,3*j,3))
            for q in range(I[-1]//2+1,I[-1]+1):
                if q%3==0:
                    continue
                A = change(I,q)
                assert normalized(I,q)==sum(c*(-s)**k for k,c in enumerate(A.charpoly().all_coeffs()))
                assert all((-1)**(h+k)*A[h,k]*A[0,0]>0
                           for h in range(A.rows) for k in range(A.cols))
                F = S.Poly(normalized(I,q)*normalized(I[:-1],q),s)
                assert F.gcd(F.diff()).degree()==0


def test_unrealized_counts():
    F = normalized(range(1,12,2),9)
    G = normalized(range(1,14,2),9)
    assert F==1+1091475*s-15471658125*s**2
    assert G==1+6548850*s-1327468267125*s**2-6272287562165625*s**3
    poly = S.Poly(F*G,s,modulus=19)
    assert poly.degree()==5 and poly.gcd(poly.diff()).degree()==0
    assert 28>=9*3 and 21>=9*1


def test_counting_model():
    def sizes(j):
        return j*(j+1)//2, j*(j-1)//2
    j = 10
    for k in range(128):
        m = 3*j+1
        u,v = sizes(j)
        assert u+v==j**2 and 4*(u+v)<441*9**k
        assert sizes(m)==(9*u+1,9*v+6*j)
        assert 9<m
        j = m
