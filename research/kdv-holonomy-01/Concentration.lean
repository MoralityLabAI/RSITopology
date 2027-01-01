import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Analysis.Calculus.Deriv.Pow
import Mathlib.Analysis.Calculus.Deriv.Comp
import Mathlib.Analysis.Calculus.Deriv.Inv
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.MeasureTheory.Integral.DominatedConvergence
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Analysis.Complex.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Positivity

/- Local projective concentration, with no PDE or polynomial degree bound.
   s = t^r, displacement = t^(r+k) w. The zero has been translated to 0. -/
set_option autoImplicit false
noncomputable section
open Filter Topology
namespace Concentration

def scaled (r k : ℕ) (u : ℂ → ℂ) (t w : ℂ) : ℂ :=
  let z := t^(r+k)*w / t^r
  z^r*u z / (t^r)^k

def area (b v : ℂ) : ℝ := 2 * ‖v‖^2 / (1 + ‖b‖^2)^2

theorem resolve (r k : ℕ) (u : ℂ → ℂ) {t : ℂ} (ht : t ≠ 0) :
    scaled r k u t = fun w => w^r * u (t^k*w) := by
  funext w
  have hz : t^(r+k)*w / t^r = t^k*w := by
    rw [pow_add, div_eq_iff (pow_ne_zero _ ht)]
    ring
  simp only [scaled, hz, mul_pow]
  rw [← pow_mul, Nat.mul_comm k r, pow_mul]
  field_simp

theorem derivative (r k : ℕ) (u : ℂ → ℂ) {t : ℂ} (ht : t ≠ 0)
    {w v : ℂ} (hu : HasDerivAt u v (t^k*w)) :
    HasDerivAt (scaled r k u t)
      (r * w^(r-1) * u (t^k*w) + w^r * (v * t^k)) w := by
  rw [resolve r k u ht]
  have h : HasDerivAt (fun x : ℂ => t^k*x) (t^k) w := by
    simpa using (hasDerivAt_id' w).const_mul (t^k)
  exact (hasDerivAt_pow r w).mul (hu.comp w h)

/-- Moving-point C¹ and pulled-back area density limits. u need only be C¹ near zero. -/
theorem profile (r k : ℕ) (hk : k ≠ 0) (u v : ℂ → ℂ)
    (h : ∀ᶠ z in 𝓝 (0:ℂ), HasDerivAt u (v z) z) (hv : ContinuousAt v 0)
    (W : ℂ → ℂ) (w : ℂ) (hw : Tendsto W (𝓝[≠] (0:ℂ)) (𝓝 w)) :
    Tendsto (fun t => scaled r k u t (W t)) (𝓝[≠] (0:ℂ)) (𝓝 (w^r * u 0)) ∧
    Tendsto (fun t => deriv (scaled r k u t) (W t)) (𝓝[≠] (0:ℂ))
      (𝓝 (r * w^(r-1) * u 0)) ∧
    Tendsto (fun t => area (scaled r k u t (W t)) (deriv (scaled r k u t) (W t)))
      (𝓝[≠] (0:ℂ)) (𝓝 (area (w^r*u 0) (r*w^(r-1)*u 0))) := by
  have ht : Tendsto (fun t : ℂ => t^k) (𝓝[≠] (0:ℂ)) (𝓝 0) := by
    have hid : Tendsto (fun t : ℂ => t) (𝓝[≠] (0:ℂ)) (𝓝 0) :=
      tendsto_id.mono_left nhdsWithin_le_nhds
    simpa [zero_pow hk] using hid.pow k
  have hz : Tendsto (fun t => t^k*W t) (𝓝[≠] (0:ℂ)) (𝓝 0) := by
    simpa using ht.mul hw
  have hu := h.self_of_nhds.continuousAt.tendsto.comp hz
  have hb : Tendsto (fun t => scaled r k u t (W t)) (𝓝[≠] (0:ℂ)) (𝓝 (w^r * u 0)) := by
    apply ((hw.pow r).mul hu).congr'
    filter_upwards [self_mem_nhdsWithin] with t ht'
    exact (congrFun (resolve r k u ht') (W t)).symm
  have hd : Tendsto (fun t => deriv (scaled r k u t) (W t)) (𝓝[≠] (0:ℂ))
      (𝓝 (r * w^(r-1) * u 0)) := by
    have a := ((hw.pow (r-1)).const_mul (r:ℂ)).mul hu
    have b := (hw.pow r).mul ((hv.tendsto.comp hz).mul ht)
    have c := a.add b
    simp only [mul_zero, add_zero] at c
    apply c.congr'
    filter_upwards [self_mem_nhdsWithin, hz.eventually h] with t ht' ht''
    exact (derivative r k u ht' ht'').deriv.symm
  refine ⟨hb, hd, ?_⟩
  exact ((hd.norm.pow 2).const_mul 2).div
    (((hb.norm.pow 2).const_add 1).pow 2) (by positivity)

/-- The variable q is squared radius, so this is area divided by 2π per dq. -/
def radial (r : ℕ) (C q : ℝ) : ℝ :=
  (r:ℝ)^2*C*q^(r-1) / (1+C*q^r)^2

theorem radial_area (r : ℕ) (c w : ℂ) :
    area (w^r*c) (r*w^(r-1)*c) = 2 * radial r (‖c‖^2) (‖w‖^2) := by
  simp only [area, radial, norm_mul, norm_pow, Complex.norm_natCast, mul_pow, ← pow_mul]
  rw [Nat.mul_comm r 2, Nat.mul_comm (r-1) 2]
  ring

theorem disk (r : ℕ) (hr : r ≠ 0) {C Q : ℝ} (hc : 0 < C) (hq : 0 ≤ Q) :
    (∫ q in (0:ℝ)..Q, radial r C q) = (r:ℝ) - r/(1+C*Q^r) := by
  let F := fun q : ℝ => (r:ℝ) - r/(1+C*q^r)
  have hn : ∀ q ∈ Set.uIcc 0 Q, 1+C*q^r ≠ 0 := by
    intro q hq'
    rw [Set.uIcc_of_le hq] at hq'
    have := hq'.1
    positivity
  have hD : ∀ q ∈ Set.uIcc 0 Q, HasDerivAt F (radial r C q) q := by
    intro q hq'
    have a := ((hasDerivAt_pow r q).const_mul C).const_add 1
    have b := ((hasDerivAt_const q (r:ℝ)).div a (hn q hq')).const_sub (r:ℝ)
    convert b using 1
    unfold radial
    ring
  have hi : ContinuousOn (radial r C) (Set.uIcc 0 Q) := by
    unfold radial
    apply ContinuousOn.div
    · fun_prop
    · fun_prop
    · exact fun q hq' => pow_ne_zero 2 (hn q hq')
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt hD (hi.intervalIntegrable)]
  simp [F, zero_pow hr]

theorem charge (r : ℕ) (hr : r ≠ 0) {C : ℝ} (hc : 0 < C) :
    Tendsto (fun Q : ℝ => ∫ q in (0:ℝ)..Q, radial r C q) atTop (𝓝 (r:ℝ)) := by
  have hd : Tendsto (fun Q : ℝ => 1+C*Q^r) atTop atTop :=
    tendsto_const_nhds.add_atTop ((tendsto_pow_atTop hr).const_mul_atTop hc)
  have h : Tendsto (fun Q : ℝ => (r:ℝ)-r/(1+C*Q^r)) atTop (𝓝 (r:ℝ)) := by
    simpa using (tendsto_const_nhds (x := (r:ℝ)) |>.sub
      ((tendsto_const_nhds (x := (r:ℝ))).div_atTop hd))
  apply h.congr'
  filter_upwards [eventually_ge_atTop (0:ℝ)] with Q hq
  exact (disk r hr hc hq).symm

/- Disk mass convergence for the actual rescaled charts, in polar coordinates.
   q is squared radius, θ measures turns. Any continuous direction of norm one
   is allowed. The usual disk uses dir θ = exp(2πiθ). -/
def point (dir : ℝ → ℂ) (q θ : ℝ) : ℂ := (Real.sqrt q : ℂ) * dir θ

def mass (b : ℂ → ℂ) (dir : ℝ → ℂ) (Q : ℝ) : ℝ :=
  ∫ q in (0:ℝ)..Q, ∫ θ in (0:ℝ)..1,
    area (b (point dir q θ)) (deriv b (point dir q θ)) / 2

def smoothArea (r k : ℕ) (u v : ℂ × ℂ → ℂ) (t w : ℂ) : ℝ :=
  area (w^r*u (t,t^k*w))
    (r*w^(r-1)*u (t,t^k*w) + w^r*(v (t,t^k*w)*t^k)) / 2

theorem smoothArea_continuous (r k : ℕ) {u v : ℂ × ℂ → ℂ}
    (hu : Continuous u) (hv : Continuous v) :
    Continuous (fun p : ℂ × ℂ => smoothArea r k u v p.1 p.2) := by
  unfold smoothArea area
  apply Continuous.div_const
  apply Continuous.div
  · fun_prop
  · fun_prop
  · intro p
    positivity

theorem point_norm {dir : ℝ → ℂ} (hd : ∀ θ, ‖dir θ‖ = 1) (q θ : ℝ) :
    ‖point dir q θ‖ = Real.sqrt q := by
  simp [point,hd,Complex.norm_real,Real.norm_eq_abs,
    abs_of_nonneg (Real.sqrt_nonneg _)]

/-- Local C¹ germs may use continuous extensions of their value and derivative.
    No derivative relation is needed away from the origin. -/
theorem mass_limit (r k : ℕ) (hr : r ≠ 0) (hk : k ≠ 0) {u v : ℂ × ℂ → ℂ}
    (hu : Continuous u) (hv : Continuous v) (hu0 : u (0,0) ≠ 0)
    (h : ∃ ε : ℝ, 0 < ε ∧ ∀ t z : ℂ, ‖t‖ < ε → ‖z‖ < ε →
        HasDerivAt (fun x => u (t,x)) (v (t,z)) z)
    {dir : ℝ → ℂ} (hd : Continuous dir) (hn : ∀ θ, ‖dir θ‖ = 1)
    {Q : ℝ} (hq : 0 ≤ Q) :
    Tendsto (fun t => mass (scaled r k (fun x => u (t,x)) t) dir Q) (𝓝[≠] (0:ℂ))
      (𝓝 ((r:ℝ) - r/(1+‖u (0,0)‖^2*Q^r))) := by
  let G := fun t : ℂ => ∫ q in (0:ℝ)..Q, ∫ θ in (0:ℝ)..1,
    smoothArea r k u v t (point dir q θ)
  have cg : Continuous G := by
    unfold G
    apply intervalIntegral.continuous_parametric_intervalIntegral_of_continuous'
    unfold Function.uncurry
    apply intervalIntegral.continuous_parametric_intervalIntegral_of_continuous'
    unfold Function.uncurry
    apply (smoothArea_continuous r k hu hv).comp
      (f := fun p : (ℂ × ℝ) × ℝ => (p.1.1, point dir p.1.2 p.2))
    unfold point
    fun_prop
  have g0 : G 0 = (r:ℝ) - r/(1+‖u (0,0)‖^2*Q^r) := by
    rw [← disk r hr (sq_pos_of_ne_zero (norm_ne_zero_iff.mpr hu0)) hq]
    unfold G
    apply intervalIntegral.integral_congr
    intro q hq'
    rw [Set.uIcc_of_le hq] at hq'
    simp [smoothArea,zero_pow hk,radial_area,point_norm hn,Real.sq_sqrt hq'.1,
      intervalIntegral.integral_const]
  rw [← g0]
  apply (tendsto_nhdsWithin_of_tendsto_nhds cg.continuousAt.tendsto).congr'
  obtain ⟨ε,hε,he⟩ := h
  have tiny : ∀ᶠ t : ℂ in 𝓝[≠] 0, ‖t‖ < ε := by
    have hid : Tendsto (fun t : ℂ => t) (𝓝[≠] 0) (𝓝 0) :=
      tendsto_id.mono_left nhdsWithin_le_nhds
    exact hid.norm.eventually (gt_mem_nhds (by simpa using hε))
  have small : ∀ᶠ t : ℂ in 𝓝[≠] 0, ‖t^k‖ * Real.sqrt Q < ε := by
    have ct : Continuous (fun t : ℂ => ‖t^k‖ * Real.sqrt Q) := by fun_prop
    have c0 : Tendsto (fun t : ℂ => ‖t^k‖ * Real.sqrt Q) (𝓝[≠] 0) (𝓝 0) := by
      simpa [zero_pow hk] using (ct.tendsto (0:ℂ)).mono_left
        (nhdsWithin_le_nhds (s := ({0} : Set ℂ)ᶜ))
    exact c0.eventually (gt_mem_nhds hε)
  filter_upwards [small,self_mem_nhdsWithin,tiny] with t ht ht0 hts
  unfold G mass
  apply intervalIntegral.integral_congr
  intro q hq'
  rw [Set.uIcc_of_le hq] at hq'
  apply intervalIntegral.integral_congr
  intro θ _
  have hz : ‖t^k * point dir q θ‖ < ε := by
    rw [norm_mul,point_norm hn]
    exact lt_of_le_of_lt (mul_le_mul_of_nonneg_left
      (Real.sqrt_le_sqrt hq'.2) (norm_nonneg _)) ht
  dsimp only
  rw [(derivative r k (fun x => u (t,x)) ht0 (he _ _ hts hz)).deriv,
      resolve r k (fun x => u (t,x)) ht0]
  rfl

/- Comparison to any competing rational power. Write s=t^m and
   the displacement as t^(m+j) w. The balance is j*r=m*k. -/
def trial (r k m j : ℕ) (u : ℂ → ℂ) (w t : ℂ) :=
  (t^j*w)^r * u (t^j*w) / (t^m)^k

theorem exponent_balance (r k m j : ℕ) (hj : j ≠ 0)
    {u : ℂ → ℂ} (hu : ContinuousAt u 0) (hc : u 0 ≠ 0) {w : ℂ} (hw : w ≠ 0) :
    (j*r = m*k → Tendsto (trial r k m j u w) (𝓝[≠] (0:ℂ)) (𝓝 (w^r * u 0))) ∧
    (j*r > m*k → Tendsto (trial r k m j u w) (𝓝[≠] (0:ℂ)) (𝓝 0)) ∧
    (j*r < m*k → Tendsto (fun t => (trial r k m j u w t)⁻¹) (𝓝[≠] (0:ℂ)) (𝓝 0)) := by
  have hid : Tendsto (fun t : ℂ => t) (𝓝[≠] (0:ℂ)) (𝓝 0) :=
    tendsto_id.mono_left nhdsWithin_le_nhds
  have hz : Tendsto (fun t : ℂ => t^j*w) (𝓝[≠] (0:ℂ)) (𝓝 0) := by
    simpa [zero_pow hj] using (hid.pow j).mul_const w
  have hv := (hu.tendsto.comp hz).const_mul (w^r)
  have eq : ∀ t : ℂ, trial r k m j u w t =
      t^(j*r) / t^(m*k) * (w^r * u (t^j*w)) := by
    intro t
    unfold trial
    rw [mul_pow, pow_mul, pow_mul]
    ring
  refine ⟨?_,?_,?_⟩
  · intro h
    apply hv.congr'
    filter_upwards [self_mem_nhdsWithin] with t ht
    rw [eq, h, div_self (pow_ne_zero _ (show t ≠ 0 from ht)), one_mul]
    rfl
  · intro h
    have hp : Tendsto (fun t : ℂ => t^(j*r-m*k)) (𝓝[≠] 0) (𝓝 0) := by
      simpa [zero_pow (Nat.sub_ne_zero_of_lt h)] using hid.pow (j*r-m*k)
    have hm := hp.mul hv
    rw [zero_mul] at hm
    apply hm.congr'
    filter_upwards [self_mem_nhdsWithin] with t ht
    rw [eq,pow_sub₀ t (show t ≠ 0 from ht) h.le]
    rfl
  · intro h
    have hp : Tendsto (fun t : ℂ => t^(m*k-j*r)) (𝓝[≠] 0) (𝓝 0) := by
      simpa [zero_pow (Nat.sub_ne_zero_of_lt h)] using hid.pow (m*k-j*r)
    have hm := hp.mul (hv.inv₀ (mul_ne_zero (pow_ne_zero _ hw) hc))
    rw [zero_mul] at hm
    apply hm.congr'
    filter_upwards [self_mem_nhdsWithin] with t ht
    simp only [eq, mul_inv, pow_sub₀ t (show t ≠ 0 from ht) h.le,
      Function.comp_apply, div_eq_mul_inv, inv_inv]
    ring

/-- A moving zero with coefficient t^a, source chart displacement t^j w,
    and s=t^m. After recentering, the weight balance is a+j*r=m*k. -/
def moving (r k m j a : ℕ) (u : ℂ × ℂ → ℂ) (t w : ℂ) :=
  t^a * (t^j*w)^r * u (t,t^j*w) / (t^m)^k

theorem concentration (r k m j a : ℕ) (hr : r ≠ 0) (hj : j ≠ 0)
    (balance : a+j*r=m*k) {u v : ℂ × ℂ → ℂ}
    (hu : Continuous u) (hv : Continuous v) (hu0 : u (0,0) ≠ 0)
    (h : ∃ ε : ℝ, 0 < ε ∧ ∀ t z : ℂ, ‖t‖ < ε → ‖z‖ < ε →
        HasDerivAt (fun x => u (t,x)) (v (t,z)) z)
    {dir : ℝ → ℂ} (hd : Continuous dir) (hn : ∀ θ, ‖dir θ‖ = 1) :
    ∃ L : ℝ → ℝ,
      (∀ Q ≥ 0, Tendsto (fun t => mass (moving r k m j a u t) dir Q)
        (𝓝[≠] (0:ℂ)) (𝓝 (L Q)) ∧ L Q = (r:ℝ) - r/(1+‖u (0,0)‖^2*Q^r)) ∧
      Tendsto L atTop (𝓝 (r:ℝ)) := by
  have hc := sq_pos_of_ne_zero (norm_ne_zero_iff.mpr hu0)
  refine ⟨fun Q => ∫ q in (0:ℝ)..Q, radial r (‖u (0,0)‖^2) q, ?_, charge r hr hc⟩
  intro Q hq
  refine ⟨?_,disk r hr hc hq⟩
  dsimp only
  rw [disk r hr hc hq]
  apply (mass_limit r j hr hj hu hv hu0 h hd hn hq).congr'
  filter_upwards [self_mem_nhdsWithin] with t ht
  have eq : moving r k m j a u t = scaled r j (fun x => u (t,x)) t := by
    rw [resolve r j _ ht]
    funext w
    unfold moving
    rw [mul_pow, ← pow_mul t j r, ← pow_mul t m k, ← balance, pow_add]
    have ht' : t ≠ 0 := ht
    field_simp
  rw [eq]

/-- A local factor z³ forces both first and second derivatives to vanish. -/
theorem cubic_flat {u v : ℂ → ℂ}
    (h : ∀ᶠ z in 𝓝 (0:ℂ), HasDerivAt u (v z) z)
    (hv : DifferentiableAt ℂ v 0) :
    deriv (fun z : ℂ => z^3*u z) 0 = 0 ∧
    deriv (deriv (fun z : ℂ => z^3*u z)) 0 = 0 := by
  have hu := h.self_of_nhds
  have h1 : deriv (fun z : ℂ => z^3*u z) =ᶠ[𝓝 (0:ℂ)]
      (fun z : ℂ => (3:ℂ)*z^2*u z + z^3*v z) := by
    filter_upwards [h] with z hz
    simpa using! ((hasDerivAt_pow 3 z).mul hz).deriv
  constructor
  · simpa using h1.self_of_nhds
  · rw [h1.deriv_eq]
    have a := ((hasDerivAt_pow 2 (0:ℂ)).const_mul 3).mul hu
    have b := (hasDerivAt_pow 3 (0:ℂ)).mul hv.hasDerivAt
    simpa using! (a.add b).deriv

/-- The self-similar KdV Riccati equation excludes any factor z³.
    z is displacement from a candidate zero, with the center translated out. -/
theorem kdv_order_cap {n : ℕ} (hn : n ≠ 0) {u v : ℂ → ℂ}
    (h : ∀ᶠ z in 𝓝 (0:ℂ), HasDerivAt u (v z) z)
    (hv : DifferentiableAt ℂ v 0) (center : ℂ) :
    let R := fun z : ℂ => z^3*u z
    deriv (deriv R) 0 ≠ 2*(R 0)^3 - 4*center*R 0 - 4*n := by
  dsimp only
  rw [(cubic_flat h hv).2]
  simp [hn]

/-- In the homogeneous KP heat case the differentiated similarity equation
    at a multiple critical point gives 1 + 3 T R'' = 0. -/
theorem kp_order_cap (T : ℂ) {u v : ℂ → ℂ}
    (h : ∀ᶠ z in 𝓝 (0:ℂ), HasDerivAt u (v z) z)
    (hv : DifferentiableAt ℂ v 0) :
    1+3*T*deriv (deriv (fun z : ℂ => z^3*u z)) 0 ≠ 0 := by
  rw [(cubic_flat h hv).2]
  simp

/-- Homogeneous area coefficient of the complex line [x:y] with tangent (p,q). -/
def homogeneous (x y p q : ℂ) : ℝ :=
  2*‖x*q-y*p‖^2 / (‖x‖^2+‖y‖^2)^2

theorem affine (b v : ℂ) : homogeneous 1 b 0 v = area b v := by
  simp [homogeneous,area]

theorem scalar_gauge (x y p q f g : ℂ) (hf : f ≠ 0) :
    homogeneous (f*x) (f*y) (g*x+f*p) (g*y+f*q) = homogeneous x y p q := by
  have h : f*x*(g*y+f*q) - f*y*(g*x+f*p) = f^2*(x*q-y*p) := by ring
  unfold homogeneous
  rw [h, norm_mul, norm_pow, norm_mul f x, norm_mul f y, mul_pow, mul_pow, mul_pow,
    ← mul_add, mul_pow]
  have hn := norm_ne_zero_iff.mpr hf
  field_simp

theorem unitary_change (a b c d x y p q : ℂ)
    (hu : ‖a*x+b*y‖^2+‖c*x+d*y‖^2 = ‖x‖^2+‖y‖^2)
    (hd : ‖a*d-b*c‖ = 1) :
    homogeneous (a*x+b*y) (c*x+d*y) (a*p+b*q) (c*p+d*q) = homogeneous x y p q := by
  have h : (a*x+b*y)*(c*p+d*q)-(c*x+d*y)*(a*p+b*q) =
      (a*d-b*c)*(x*q-y*p) := by ring
  unfold homogeneous
  rw [h, hu, norm_mul, hd, one_mul]

/- The six-pole example, in the slice variable z=x/s. -/
namespace Six
def F (z : ℂ) := z^6-5*z^3-5
def G (z : ℂ) := z^3-1
def P (z : ℂ) := -3*(z^6-2*z^3+10)
def U (z : ℂ) := P z / (F z * G z)
def V (z : ℂ) :=
  ((-3*(6*z^5-6*z^2))*(F z*G z) -
   P z*((6*z^5-15*z^2)*G z+F z*(3*z^2))) / (F z*G z)^2

theorem factor (z : ℂ) :
    (deriv G z * F z - G z * deriv F z) / (F z * G z) = z^2 * U z := by
  have g := (hasDerivAt_pow 3 z).sub_const 1
  have f : HasDerivAt F _ z :=
    ((hasDerivAt_pow 6 z).sub ((hasDerivAt_pow 3 z).const_mul 5)).sub_const 5
  unfold G
  rw [g.deriv, f.deriv]
  unfold U F P G
  simp only [div_eq_mul_inv]
  norm_num
  ring

theorem atOrigin : U 0 = -6 := by norm_num [U,F,G,P]

theorem regular :
    (∀ᶠ z in 𝓝 (0:ℂ), HasDerivAt U (V z) z) ∧ ContinuousAt V 0 := by
  have hn : F 0 * G 0 ≠ 0 := by norm_num [F,G]
  have hc : Continuous (fun z => F z * G z) := by unfold F G; fun_prop
  constructor
  · filter_upwards [hc.continuousAt.eventually_ne hn] with z hz
    have g : HasDerivAt G (3*z^2) z := by
      convert (hasDerivAt_pow 3 z).sub_const 1 using 1
      rfl
    have f : HasDerivAt F (6*z^5-15*z^2) z := by
      have h := ((hasDerivAt_pow 6 z).sub ((hasDerivAt_pow 3 z).const_mul 5)).sub_const 5
      convert h using 1
      · rfl
      · norm_num; ring
    have p : HasDerivAt P (-3*(6*z^5-6*z^2)) z := by
      have h := (((hasDerivAt_pow 6 z).sub ((hasDerivAt_pow 3 z).const_mul 2)).add_const 10).const_mul (-3)
      convert h using 1
      · rfl
      · norm_num; ring
    exact p.div (f.mul g) hz
  · unfold V
    apply ContinuousAt.div
    · unfold F G P; fun_prop
    · unfold F G; fun_prop
    · exact pow_ne_zero 2 hn

/-- At displacement s^(3/2) the tangent profile survives. At s² its
    pulled-back area tends to zero, even along moving test points. -/
theorem counterexample (W : ℂ → ℂ) (w : ℂ) (hw : Tendsto W (𝓝[≠] (0:ℂ)) (𝓝 w)) :
    Tendsto (fun t => area (scaled 2 1 U t (W t)) (deriv (scaled 2 1 U t) (W t)))
        (𝓝[≠] (0:ℂ)) (𝓝 (area (w^2*(-6)) (2*w*(-6)))) ∧
    Tendsto (fun s => area (s * scaled 2 1 U s (W s))
      (deriv (fun b => s * scaled 2 1 U s b) (W s))) (𝓝[≠] (0:ℂ)) (𝓝 0) := by
  obtain ⟨ha,hb,hc⟩ := profile 2 1 one_ne_zero U V regular.1 regular.2 W w hw
  refine ⟨by simpa [atOrigin] using hc, ?_⟩
  have hid : Tendsto (fun t : ℂ => t) (𝓝[≠] (0:ℂ)) (𝓝 0) :=
    tendsto_id.mono_left nhdsWithin_le_nhds
  have hd : Tendsto (fun s => deriv (fun b => s * scaled 2 1 U s b) (W s))
      (𝓝[≠] (0:ℂ)) (𝓝 0) := by
    have ht := hid.mul hb
    rw [zero_mul] at ht
    apply ht.congr'
    have hz : Tendsto (fun s => s^1 * W s) (𝓝[≠] (0:ℂ)) (𝓝 0) := by
      simpa using hid.mul hw
    filter_upwards [hz.eventually regular.1,self_mem_nhdsWithin] with s hs hs0
    have he := derivative 2 1 U hs0 hs
    exact (by rw [(he.const_mul s).deriv,he.deriv])
  have h0 := hid.mul ha
  rw [zero_mul] at h0
  have hA : Continuous (fun p : ℂ × ℂ => area p.1 p.2) := by
    unfold area
    apply Continuous.div
    · fun_prop
    · fun_prop
    · intro p; positivity
  have h := (hA.tendsto (0,0)).comp (h0.prodMk_nhds hd)
  simpa [Function.comp_def,area] using h

theorem innerChart (s w : ℂ) (hs : s ≠ 0) :
    trial 2 1 1 1 U w s = s * scaled 2 1 U s w := by
  rw [resolve 2 1 U hs]
  unfold trial
  field_simp

end Six

#print axioms Six.factor
#print axioms Six.atOrigin
#print axioms Six.regular
#print axioms Six.counterexample
#print axioms Six.innerChart
#print axioms resolve
#print axioms derivative
#print axioms profile
#print axioms radial_area
#print axioms disk
#print axioms charge
#print axioms smoothArea_continuous
#print axioms point_norm
#print axioms mass_limit
#print axioms exponent_balance
#print axioms concentration
#print axioms cubic_flat
#print axioms kdv_order_cap
#print axioms kp_order_cap
#print axioms affine
#print axioms scalar_gauge
#print axioms unitary_change
end Concentration
