import Resolution

/- A single rational KP field.  k=L-2, so e=2*k+4 and y=z^e,
   h=z². t is independent of k. -/
set_option autoImplicit false
noncomputable section
open Filter Topology
namespace FixedKP

def p (x t : ℂ) := x^2*(1+x)+6*t
def D (x : ℂ) := 2*x+3*x^2
def A (x : ℂ) := 2+6*x
def g (x y : ℂ) := D x+6*y
def tau (x y t : ℂ) :=
  p x t ^ 2 + 2*y*(A x*p x t-D x ^ 2) - A x ^ 2*y^2 + 24*y^3
def jet (x y t : ℂ) : ℂ × ℂ :=
  (tau x y t*g x y, A x*tau x y t-2*g x y ^ 2*(p x t-A x*y))

theorem cancel_linear (x y t : ℂ) :
    (jet x y t).2 = p x t*(A x*p x t-2*D x ^ 2)+8*y*p x t+
      y^2*(-A x ^ 3+24*A x*D x-72*p x t+96*A x*y) := by
  unfold jet tau g D A
  dsimp
  ring

def time (h : ℂ) := -4*h*(1-h)^2/(6*(1+3*h)^3)
def coeff : ℕ → ℂ × ℂ
  | 0 => (2,-2)
  | i+1 => ((coeff i).2,-3*(coeff i).1)
def R (i : ℕ) (z : ℂ) := ((coeff i).1+z*(coeff i).2)/(1+3*z^2)
def C (z : ℂ) := z*R 0 z

theorem backbone (z : ℂ) (hz : 1+3*z^2 ≠ 0) : p (C z) (time (z^2)) = 0 := by
  let b := 1+3*z^2
  have mul : C z * b = z*(2+z*(-2)) := by
    unfold C R b
    rw [mul_assoc,div_mul_cancel₀ _ hz,coeff]
  apply mul_right_cancel₀ (pow_ne_zero 3 hz)
  change p (C z) (time (z^2)) * b^3 = 0*b^3
  calc
    _ = (C z*b)^2 * (b+C z*b)+time (z^2)*(6*b^3) := by unfold p; ring
    _ = _ := by
      rw [mul]
      unfold time b
      rw [div_mul_cancel₀ _ (mul_ne_zero (by norm_num) (pow_ne_zero 3 hz))]
      ring

theorem live (i : ℕ) : (coeff i).1 ≠ 0 ∧ (coeff i).2 ≠ 0 := by
  induction i with
  | zero => norm_num [coeff]
  | succ i ih => simp [coeff,ih.1,ih.2]

theorem tail (i : ℕ) (z : ℂ) (hz : 1+3*z^2 ≠ 0) :
    R i z = (coeff i).1+z*R (i+1) z := by
  apply mul_right_cancel₀ hz
  unfold R
  rw [add_mul, mul_assoc z, div_mul_cancel₀ _ hz,div_mul_cancel₀ _ hz,coeff]
  ring

/-- Finite center followed by the coefficient at level i+1. -/
def X (i : ℕ) (z w : ℂ) := C z+z^(i+1)*(w-R i z)

theorem start (z w : ℂ) : X 0 z w = z*w := by unfold X C; ring

theorem nested (i : ℕ) (z w : ℂ) (hz : 1+3*z^2 ≠ 0) :
    X (i+1) z w = X i z ((coeff i).1+z*w) := by
  unfold X
  rw [tail i z hz,pow_succ _ (i+1)]
  ring

def U (i : ℕ) (z w : ℂ) := R 0 z+z^(i+1)*(w-R (i+1) z)
def V (i : ℕ) (z w : ℂ) := (w-R (i+1) z)*
  (U i z w+R 0 z+z*(U i z w ^ 2+U i z w*R 0 z+R 0 z ^ 2))
def J (i : ℕ) (z w : ℂ) := 2*U i z w+3*z*U i z w ^ 2

theorem chart_x (i : ℕ) (z w : ℂ) : X (i+1) z w = z*U i z w := by
  unfold X C U
  rw [pow_succ z (i+1)]
  ring

theorem chart_p (i : ℕ) (z w : ℂ) (hz : 1+3*z^2 ≠ 0) :
    p (X (i+1) z w) (time (z^2)) = z^(i+2)*z*V i z w := by
  let x := X (i+1) z w
  have diff : p x (time (z^2))-p (C z) (time (z^2)) =
      (x-C z)*(x+C z+x^2+x*C z+C z ^ 2) := by unfold p; ring
  have off : x-C z = z^(i+2)*(w-R (i+1) z) := by
    unfold x X
    rw [add_sub_cancel_left]
  rw [backbone z hz,sub_zero,off] at diff
  unfold x at diff
  rw [diff,chart_x]
  unfold V C
  ring

theorem chart_d (i : ℕ) (z w : ℂ) : D (X (i+1) z w) = z*J i z w := by
  rw [chart_x]
  unfold D J
  ring

/-- Use j=i+2, e=2*k+4. u=z^j, v=z^(e-j), l=z^(e-3), b=z^(j-1).
    A local polynomial identity avoids any division by z. -/
def norm (z u v l b y a d p : ℂ) : ℂ × ℂ :=
  ((u*p^2+2*v*(a*b*p-d^2)-a^2*v*z*l+24*v*z*l*y)*(d+6*z^2*l),
   p*(a*b*p-2*d^2)+8*z*l*p+v*l*(-a^3+24*a*z*d-72*u*z*p+96*a*y))

set_option maxHeartbeats 750000 in
theorem factor (z u v l b y a d p : ℂ) (hu : u = b*z)
    (hy : y = u*v) (hl : y = z^3*l) :
    (((u*z*p)^2+2*y*(a*(u*z*p)-(z*d)^2)-a^2*y^2+24*y^3)*(z*d+6*y),
      u*z*p*(a*(u*z*p)-2*(z*d)^2)+8*y*(u*z*p)+
        y^2*(-a^3+24*a*(z*d)-72*(u*z*p)+96*a*y)) =
      (u*z^3) • norm z u v l b y a d p := by
  have y2 : y^2 = u*v*z^3*l := by rw [sq]; exact congrArg₂ (· * ·) hy hl |>.trans (by ring)
  have y3 : y^3 = u*v*z^3*l*y := by rw [pow_succ,y2]
  have ht : (u*z*p)^2+2*y*(a*(u*z*p)-(z*d)^2)-a^2*y^2+24*y^3 =
      u*z^2*(u*p^2+2*v*(a*b*p-d^2)-a^2*v*z*l+24*v*z*l*y) := by
    rw [y3,y2]
    rw [hy,hu]
    ring
  ext1
  · simp only [norm,Prod.smul_fst,smul_eq_mul,ht]
    rw [hl]
    ring
  · simp only [norm,Prod.smul_snd,smul_eq_mul]
    rw [y2,hl,hu]
    ring

def profile (k i : ℕ) (z w : ℂ) : ℂ × ℂ :=
  norm z (z^(i+2)) (z^(2*k+2-i)) (z^(2*k+1)) (z^(i+1)) (z^(2*k+4))
    (A (X (i+1) z w)) (J i z w) (V i z w)

theorem normalize {k i : ℕ} (hi : i ≤ 2*k+2) (z w : ℂ) (hz : 1+3*z^2 ≠ 0) :
    jet (X (i+1) z w) (z^(2*k+4)) (time (z^2)) = z^(i+5) • profile k i z w := by
  have eq := factor z (z^(i+2)) (z^(2*k+2-i)) (z^(2*k+1)) (z^(i+1))
    (z^(2*k+4)) (A (X (i+1) z w)) (J i z w) (V i z w)
    (pow_succ z (i+1)) (by rw [← pow_add]; congr 1; omega)
    (by rw [← pow_add]; congr 1; omega)
  rw [← pow_add] at eq
  apply Prod.ext
  · simp only [jet,tau,g,chart_p i z w hz,chart_d]
    exact congrArg Prod.fst eq
  · rw [cancel_linear,chart_p i z w hz,chart_d]
    exact congrArg Prod.snd eq

def face (k i : ℕ) (w : ℂ) : ℂ × ℂ :=
  (if i = 2*k+2 then -128 else 0,-128*(w-(coeff (i+1)).1))

theorem at_zero {k i : ℕ} (hi : i ≤ 2*k+2) (w : ℂ) :
    profile k i 0 w = face k i w := by
  have hr : ∀ j, R j 0 = (coeff j).1 := by intro j; simp [R]
  have hu : U i 0 w = 2 := by simp [U,hr,coeff]
  have hv : V i 0 w = (w-(coeff (i+1)).1)*4 := by
    simp only [V,hu,hr,coeff]
    ring
  have hj : J i 0 w = 4 := by simp [J,hu]; norm_num
  rcases hi.eq_or_lt with eq|lt
  · ext1 <;> simp only [profile,norm,face,hv,hj,ite_eq_left eq,show 2*k+2-i = 0 by omega,
      pow_zero,zero_pow (by omega : i+1 ≠ 0),zero_pow (by omega : i+2 ≠ 0),
      zero_pow (by omega : 2*k+1 ≠ 0)] <;> ring
  · simp [profile,norm,face,hv,hj,lt.ne,zero_pow (Nat.sub_pos_of_lt lt).ne']
    ring

end FixedKP
namespace FixedKP

def outer (k : ℕ) (z w : ℂ) : ℂ × ℂ :=
  norm z z (z^(2*k+3)) (z^(2*k+1)) 1 (z^(2*k+4)) (A (z*w)) (2*w+3*z*w^2)
    (w^2*(1+z*w)-R 0 z ^ 2*(1+C z))

theorem outer_normalize (k : ℕ) (z w : ℂ) (hz : 1+3*z^2 ≠ 0) :
    jet (z*w) (z^(2*k+4)) (time (z^2)) = z^4 • outer k z w := by
  have hp : p (z*w) (time (z^2)) = z*z*(w^2*(1+z*w)-R 0 z ^ 2*(1+C z)) := by
    have he := backbone z hz
    unfold p C at he ⊢
    linear_combination he
  have hd : D (z*w) = z*(2*w+3*z*w^2) := by unfold D; ring
  have eq := factor z z (z^(2*k+3)) (z^(2*k+1)) 1 (z^(2*k+4))
    (A (z*w)) (2*w+3*z*w^2) (w^2*(1+z*w)-R 0 z ^ 2*(1+C z))
    (by ring) (by rw [pow_succ z (2*k+3)]; ring)
    (by rw [← pow_add]; congr 1; omega)
  rw [show z*z^3 = z^4 by ring] at eq
  apply Prod.ext
  · simp only [jet,tau,g,hp,hd]
    exact congrArg Prod.fst eq
  · rw [cancel_linear,hp,hd]
    exact congrArg Prod.snd eq

theorem outer_face (k : ℕ) (w : ℂ) :
    outer k 0 w = (0,(w^2-4)*(-6*w^2-8)) := by
  simp [outer,norm,C,R,A,coeff]
  ring

theorem limit {k i : ℕ} (hi : i ≤ 2*k+2) (w : ℂ) :
    Tendsto (fun z : ℂ => (z^(i+5))⁻¹ • jet (X (i+1) z w) (z^(2*k+4)) (time (z^2)))
      (𝓝[≠] 0) (𝓝 (face k i w)) := by
  have hn : (1:ℂ)+3*(0:ℂ)^2 ≠ 0 := by norm_num
  have hc : ContinuousAt (fun z : ℂ => profile k i z w) 0 := by
    unfold profile norm V A X C J U R
    fun_prop (disch := exact hn)
  rw [← at_zero hi]
  apply (hc.tendsto.mono_left nhdsWithin_le_nhds).congr'
  have hden : ∀ᶠ z : ℂ in 𝓝[≠] 0, 1+3*z^2 ≠ 0 :=
    ((show Continuous (fun z : ℂ => 1+3*z^2) by fun_prop).continuousAt.eventually_ne hn).filter_mono
      nhdsWithin_le_nhds
  filter_upwards [self_mem_nhdsWithin,hden] with z ne hd
  have nz : z ≠ 0 := ne
  rw [normalize hi z w hd,inv_smul_smul₀ (pow_ne_zero _ nz)]

theorem chain (k : ℕ) :
    outer k 0 2 = 0 ∧
    (∀ i < 2*k+2, ∀ w, face k i w = 0 ↔ w = (coeff (i+1)).1) ∧
    (∀ i, (coeff i).1 ≠ 0) ∧
    (∀ w, (face k (2*k+2) w).1 ≠ 0) ∧
    face k (2*k+2) 0 ≠ face k (2*k+2) 1 ∧
    1+(2*k+2+1) = 2*(k+2) := by
  refine ⟨?_,?_,fun i => (live i).1,?_,?_,by omega⟩
  · norm_num [outer_face,Prod.ext_iff]
  · intro i hi w
    simp [face,hi.ne,Prod.ext_iff,sub_eq_zero]
  · intro w
    norm_num [face]
  · intro he
    have eq := congrArg Prod.snd he
    simp [face] at eq
    have bad : (128:ℂ) = 0 := by linear_combination eq
    norm_num at bad

end FixedKP
namespace FixedKP

/-- Two dominant Lagrange summands of the inverse of P modulo Q.
    p± and q± are the rescaled value and derivative of the denominator
    of the interpolation weights. r collects the other five nodes. -/
theorem leading_inverse {p₁ p₂ q₁ q₂ r : ℂ → ℂ}
    (ha : Tendsto p₁ (𝓝[≠] 0) (𝓝 (-128)))
    (hb : Tendsto p₂ (𝓝[≠] 0) (𝓝 128))
    (hc : Tendsto q₁ (𝓝[≠] 0) (𝓝 (-128)))
    (hd : Tendsto q₂ (𝓝[≠] 0) (𝓝 128))
    (hr : Tendsto r (𝓝[≠] 0) (𝓝 0)) :
    Tendsto (fun z => -12*((p₁ z*q₁ z)⁻¹+(p₂ z*q₂ z)⁻¹)+r z)
      (𝓝[≠] 0) (𝓝 (-3/2048)) := by
  have h := ((((ha.mul hc).inv₀ (by norm_num)).add
    ((hb.mul hd).inv₀ (by norm_num))).const_mul (-12)).add hr
  norm_num at h ⊢
  exact h

/-- With L=k+2, the 2L edges divided by the least exponent L+3. -/
theorem rate :
    Tendsto (fun k : ℕ => (↑(1+(2*k+2+1)):ℝ) / ↑(k+5)) atTop (𝓝 2) := by
  have div : Tendsto (fun k : ℕ => (6:ℝ)/(k+5)) atTop (𝓝 0) :=
    tendsto_const_nhds.div_atTop (tendsto_atTop_mono (fun _ => by linarith)
      tendsto_natCast_atTop_atTop)
  have eq : (fun k : ℕ => (↑(1+(2*k+2+1)):ℝ)/↑(k+5)) =
      fun k : ℕ => 2-6/((k:ℝ)+5) := by
    funext k
    push_cast
    field_simp
    ring
  rw [eq]
  simpa using div.const_sub 2

end FixedKP
