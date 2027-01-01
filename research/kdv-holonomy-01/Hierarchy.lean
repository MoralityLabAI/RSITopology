import Mathlib.Analysis.Calculus.Deriv.Pow
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.MeasureTheory.Integral.DominatedConvergence
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.Analysis.Complex.Basic
import Mathlib.Analysis.Complex.Polynomial.Basic
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.LinearCombination

/- Boundary flux on a Newton edge. Parameter exponents are natural numbers
   after a common ramification. Angular variable is measured in turns. -/
set_option autoImplicit false
noncomputable section
open Filter Topology Polynomial
namespace Hierarchy

abbrev V := ℂ × ℂ


def dot (p q : V) : ℝ :=
  p.1.re*q.1.re + p.1.im*q.1.im + p.2.re*q.2.re + p.2.im*q.2.im

def size (p : V) : ℝ := dot p p

def boundary {Y : Type} (F D : (Y × ℝ → V)) (t : Y) : ℝ :=
  ∫ θ in (0:ℝ)..1, dot (F (t,θ)) (D (t,θ)) / size (F (t,θ))

theorem positive {p : V} (hp : p ≠ 0) : 0 < size p := by
  have he : size p = Complex.normSq p.1 + Complex.normSq p.2 := by
    simp only [size, dot, Complex.normSq_apply]
    ring
  rw [he]
  by_cases h : p.1 = 0
  · have h' : p.2 ≠ 0 := fun hh => hp (Prod.ext h hh)
    simpa [h] using Complex.normSq_pos.mpr h'
  · exact add_pos_of_pos_of_nonneg (Complex.normSq_pos.mpr h) (Complex.normSq_nonneg _)

theorem dot_smul (p : V) (c : ℝ) : dot p (c • p) = c * size p := by
  simp only [dot, size, Prod.smul_fst, Prod.smul_snd, Complex.smul_re,
    Complex.smul_im, smul_eq_mul]
  ring

/-- Joint nonvanishing is needed only on the limiting circle, even if the
    face has a common polynomial factor with roots inside the disk. -/
theorem boundary_limit {Y : Type} [TopologicalSpace Y] [FirstCountableTopology Y] [Zero Y]
    {F D : (Y × ℝ → V)} (hf : Continuous F) (hd : Continuous D)
    (hn : ∀ θ ∈ Set.uIcc (0:ℝ) 1, F (0,θ) ≠ 0) :
    Tendsto (boundary F D) (𝓝 0) (𝓝 (boundary F D 0)) := by
  let S := Set.uIcc (0:ℝ) 1
  have hc : Continuous (fun p => size (F p)) := by unfold size dot; fun_prop
  have hs : IsCompact S := isCompact_uIcc
  obtain ⟨a, ha, hmin⟩ := hs.exists_isMinOn Set.nonempty_uIcc
    (f := fun θ => size (F (0,θ))) (by unfold size dot; fun_prop)
  let b := size (F (0,a)) / 2
  have hb : 0 < b := half_pos (positive (hn a ha))
  have hsub : ({0} : Set Y) ×ˢ S ⊆ {p | b < size (F p)} := by
    rintro ⟨t, θ⟩ ⟨ht, hθ⟩
    change t = 0 at ht
    subst t
    exact lt_of_lt_of_le (half_lt_self (positive (hn a ha))) (hmin hθ)
  obtain ⟨u, v, hu, _, hu0, hv, huv⟩ := generalized_tube_lemma isCompact_singleton hs
    (isOpen_lt continuous_const hc) hsub
  let B := fun t : Y => ∫ θ in (0:ℝ)..1,
    dot (F (t,θ)) (D (t,θ)) / max b (size (F (t,θ)))
  have hB : Continuous B := by
    apply intervalIntegral.continuous_parametric_intervalIntegral_of_continuous'
    unfold Function.uncurry
    apply Continuous.div
    · unfold dot; fun_prop
    · exact continuous_const.max hc
    · intro p; exact (lt_of_lt_of_le hb (le_max_left _ _)).ne'
  have hEq : ∀ t ∈ u, B t = boundary F D t := by
    intro t ht
    apply intervalIntegral.integral_congr
    intro θ hθ
    have hh : b < size (F (t,θ)) := huv (Set.mk_mem_prod ht (hv hθ))
    simp [max_eq_right hh.le]
  have hz : (0:Y) ∈ u := hu0 rfl
  rw [← hEq 0 hz]
  exact (hB.tendsto 0).congr' (Filter.eventually_of_mem (hu.mem_nhds hz) hEq)

theorem monomial_flux {Y : Type} [TopologicalSpace Y] [FirstCountableTopology Y] [Zero Y]
    {F D : (Y × ℝ → V)} (hf : Continuous F) (hd : Continuous D)
    (m : ℕ) (hn : ∀ θ, F (0,θ) ≠ 0)
    (he : ∀ θ, D (0,θ) = (m:ℝ) • F (0,θ)) :
    Tendsto (boundary F D) (𝓝 0) (𝓝 (m:ℝ)) := by
  have h0 : boundary F D 0 = (m:ℝ) := by
    unfold boundary
    have h : ∀ θ, dot (F (0,θ)) (D (0,θ)) / size (F (0,θ)) = (m:ℝ) := by
      intro θ
      rw [he, dot_smul, mul_div_cancel_right₀ _ (positive (hn θ)).ne']
    simp_rw [h]
    simp
  exact h0 ▸ boundary_limit hf hd (fun θ _ => hn θ)

/-- The lower face inequality is non-strict at the next scale L.
    Every intermediate l selects exactly the incoming index m. -/
theorem strict_weight {m j l L ν : ℕ} (hl : 0 < l) (hr : l < L) (hj : j ≠ m)
    (h : L*m ≤ ν + L*j) : l*m < ν + l*j := by
  rcases lt_or_gt_of_ne hj with lt | gt
  · have hpos := Nat.mul_pos (Nat.sub_pos_of_lt hr) (Nat.sub_pos_of_lt lt)
    have h1 : (L-l) + l = L := Nat.sub_add_cancel hr.le
    have h2 : (m-j) + j = m := Nat.sub_add_cancel lt.le
    nlinarith [congrArg (fun k => k*m) h1, congrArg (fun k => k*j) h1,
      congrArg (fun k => (L-l)*k) h2]
  · exact lt_of_lt_of_le (Nat.mul_lt_mul_of_pos_left gt hl) (Nat.le_add_left _ _)

def term (c : ℝ → V) (w : ℝ → ℂ) (j k : ℕ) (p : ℝ × ℝ) : V :=
  ((p.1 : ℂ)^k * w p.2 ^ j) • c p.1

def val (I : Finset ℕ) (c : ℕ → ℝ → V) (w : ℝ → ℂ) (k : ℕ → ℕ) : (ℝ × ℝ → V) :=
  fun p => ∑ j ∈ I, term (c j) w j (k j) p

def euler (I : Finset ℕ) (c : ℕ → ℝ → V) (w : ℝ → ℂ) (k : ℕ → ℕ) : (ℝ × ℝ → V) :=
  fun p => ∑ j ∈ I, (j:ℝ) • term (c j) w j (k j) p

/-- For a joint Newton polygon the measured boundary mean converges to
    the incoming multiplicity. c j is the continuous coefficient pair
    remaining after extracting its joint order ν j. -/
theorem newton_flux (I : Finset ℕ) (c : ℕ → ℝ → V) (w : ℝ → ℂ) (ν : ℕ → ℕ)
    {m l L : ℕ} (hm : m ∈ I) (hν : ν m = 0) (hn : c m 0 ≠ 0)
    (hc : ∀ j ∈ I, Continuous (c j)) (hw : Continuous w) (hw' : ∀ θ, w θ ≠ 0)
    (hl : 0 < l) (hr : l < L) (face : ∀ j ∈ I, L*m ≤ ν j + L*j) :
    let k := fun j => ν j + l*j - l*m
    Tendsto (boundary (val I c w k) (euler I c w k)) (𝓝 0) (𝓝 (m:ℝ)) := by
  intro k
  have hterm : ∀ j ∈ I, Continuous (term (c j) w j (k j)) := by
    intro j hj
    have := hc j hj
    unfold term
    fun_prop
  have off : ∀ θ j, j ∈ I → j ≠ m → term (c j) w j (k j) (0,θ) = 0 := by
    intro θ j hj hne
    have hk : k j ≠ 0 := (Nat.sub_pos_of_lt (strict_weight hl hr hne (face j hj))).ne'
    simp [term, zero_pow hk]
  have hv : ∀ θ, val I c w k (0,θ) = term (c m) w m (k m) (0,θ) :=
    fun θ => Finset.sum_eq_single_of_mem m hm (off θ)
  apply monomial_flux
  · exact continuous_finsetSum I hterm
  · exact continuous_finsetSum I fun j hj => (hterm j hj).const_smul (j:ℝ)
  · intro θ
    rw [hv]
    have hk : k m = 0 := by simp [k, hν]
    simp only [term, hk, pow_zero, one_mul]
    exact smul_ne_zero (pow_ne_zero _ (hw' θ)) hn
  · intro θ
    rw [hv]
    exact Finset.sum_eq_single_of_mem m hm (fun j hj hjm => by rw [off θ j hj hjm, smul_zero])
/-- Degree in the affine chart, with no assumption that both coordinates
    survive. A constant face can send its entire charge to descendants. -/
def deg (A B : ℂ[X]) : ℕ := max A.natDegree B.natDegree

theorem split_charge (H A B : ℂ[X]) (h : H ≠ 0) (p : A ≠ 0 ∨ B ≠ 0) :
    deg (H*A) (H*B) = deg A B + H.roots.card := by
  unfold deg
  rw [← (IsAlgClosed.splits H).natDegree_eq_card_roots]
  by_cases ha : A = 0
  · have hb := p.resolve_left (not_not.mpr ha)
    simp [ha, natDegree_mul h hb, Nat.add_comm]
  by_cases hb : B = 0
  · simp [hb, natDegree_mul h ha, Nat.add_comm]
  rw [natDegree_mul h ha, natDegree_mul h hb]
  omega

/-- Subtracting the smaller disks recovers the degree of this particular
    component, even for a nonconstant face with unresolved common zeros.
    The unused leading degree at the global root is the hole at infinity. -/
theorem exclusive_limit {ι : Type} (I : Finset ι) (H A B : ℂ[X])
    (h : H ≠ 0) (p : A ≠ 0 ∨ B ≠ 0) (extra : ℕ)
    (weight : ι → ℕ) (count : ∑ i ∈ I, weight i = H.roots.card + extra)
    (incoming : ℝ → ℝ) (child : ι → ℝ → ℝ)
    (hi : Tendsto incoming (𝓝 0) (𝓝 ((deg (H*A) (H*B) + extra : ℕ) : ℝ)))
    (hc : ∀ i ∈ I, Tendsto (child i) (𝓝 0) (𝓝 (weight i : ℝ))) :
    Tendsto (fun t => incoming t - ∑ i ∈ I, child i t) (𝓝 0) (𝓝 (deg A B : ℝ)) := by
  have full : deg (H*A) (H*B) + extra = deg A B + ∑ i ∈ I, weight i := by
    rw [split_charge H A B h p, count, Nat.add_assoc]
  rw [full, Nat.cast_add, Nat.cast_sum] at hi
  simpa only [add_sub_cancel_right] using hi.sub (tendsto_finsetSum I hc)

/-- A finite forest. Indices are its incoming budget and the list of
    reduced component degrees. Children include every zero with its order. -/
inductive Forest : ℕ → List ℕ → Prop where
  | nil : Forest 0 []
  | join {m n : ℕ} {xs ys : List ℕ} :
      Forest m xs → Forest n ys → Forest (m+n) (xs ++ ys)
  | face (H A B : ℂ[X]) (h : H ≠ 0) (p : A ≠ 0 ∨ B ≠ 0)
      (extra : ℕ) {xs : List ℕ} :
      Forest (H.roots.card + extra) xs →
      Forest (deg (H*A) (H*B) + extra) (deg A B :: xs)

theorem conserve {m : ℕ} {xs : List ℕ} (tree : Forest m xs) : xs.sum = m := by
  induction tree with
  | nil => rfl
  | join _ _ h1 h2 => simp [h1, h2]
  | face H A B h p _ _ ih => rw [List.sum_cons, ih, split_charge H A B h p, Nat.add_assoc]
open MeasureTheory

/-- Integrate a polar divergence on the unit square in radius and turns.
    The angular term cancels. -/
theorem polar_green (A B U W : ℝ × ℝ → ℝ)
    (hu : Continuous U) (hw : Continuous W)
    (ha : ∀ r θ, HasDerivAt (fun q => A (q,θ)) (U (r,θ)) r)
    (hb : ∀ r θ, HasDerivAt (fun φ => B (r,φ)) (W (r,θ)) θ)
    (hz : ∀ θ, A (0,θ) = 0) (hp : ∀ r, B (r,1) = B (r,0)) :
    (∫ r in (0:ℝ)..1, ∫ θ in (0:ℝ)..1, U (r,θ) + W (r,θ)) =
      ∫ θ in (0:ℝ)..1, A (1,θ) := by
  have collapse : ∀ r, (∫ θ in (0:ℝ)..1, U (r,θ) + W (r,θ)) =
      ∫ θ in (0:ℝ)..1, U (r,θ) := by
    intro r
    have h1 : Continuous (fun θ => U (r,θ)) := by fun_prop
    have h2 : Continuous (fun θ => W (r,θ)) := by fun_prop
    rw [intervalIntegral.integral_add (h1.intervalIntegrable _ _) (h2.intervalIntegrable _ _)]
    rw [intervalIntegral.integral_eq_sub_of_hasDerivAt (f := fun θ => B (r,θ))
      (fun θ _ => hb r θ) (h2.intervalIntegrable _ _), hp, sub_self, add_zero]
  simp_rw [collapse]
  have hi : IntegrableOn (Function.uncurry (fun r θ => U (r,θ)))
      (Set.uIoc (0:ℝ) 1 ×ˢ Set.uIoc (0:ℝ) 1) := by
    rw [Set.uIoc_of_le zero_le_one]
    exact (hu.continuousOn.integrableOn_compact
      ((isCompact_Icc (a := (0:ℝ)) (b := 1)).prod isCompact_Icc)).mono_set
        (Set.prod_mono Set.Ioc_subset_Icc_self Set.Ioc_subset_Icc_self)
  rw [intervalIntegral_intervalIntegral_swap hi]
  apply intervalIntegral.integral_congr
  intro θ _
  have h1 : Continuous (fun r => U (r,θ)) := by fun_prop
  change (∫ r in (0:ℝ)..1, U (r,θ)) = A (1,θ)
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt (f := fun r => A (r,θ))
    (fun r _ => ha r θ) (h1.intervalIntegrable _ _), hz, sub_zero]

/-- S=|F|², R=F·v, T=F·(iv), C=|v|², E=F·∂ᵣv for v=∂ᵣF.
    These are the scalar polar Cauchy–Riemann hypotheses. -/
structure Polar where
  S : ℝ × ℝ → ℝ
  R : ℝ × ℝ → ℝ
  T : ℝ × ℝ → ℝ
  C : ℝ × ℝ → ℝ
  E : ℝ × ℝ → ℝ
  speed : ℝ
  hs : speed ≠ 0
  nz : ∀ p, S p ≠ 0
  cs : Continuous S
  cr : Continuous R
  ct : Continuous T
  cc : Continuous C
  ce : Continuous E
  period : ∀ r, T (r,1) / S (r,1) = T (r,0) / S (r,0)
  sr : ∀ r θ, HasDerivAt (fun q => S (q,θ)) (2 * R (r,θ)) r
  st : ∀ r θ, HasDerivAt (fun φ => S (r,φ)) (2 * speed * r * T (r,θ)) θ
  rr : ∀ r θ, HasDerivAt (fun q => R (q,θ)) (C (r,θ) + E (r,θ)) r
  tt : ∀ r θ, HasDerivAt (fun φ => T (r,φ))
    (speed * (r * C (r,θ) - R (r,θ) - r * E (r,θ))) θ

def disk (f : Polar) : ℝ :=
  ∫ r in (0:ℝ)..1, ∫ θ in (0:ℝ)..1,
    2*r*(f.S (r,θ)*f.C (r,θ) - f.R (r,θ)^2 - f.T (r,θ)^2) / f.S (r,θ)^2

theorem disk_eq (f : Polar) :
    disk f = ∫ θ in (0:ℝ)..1, f.R (1,θ) / f.S (1,θ) := by
  let A := fun p : ℝ × ℝ => p.1 * f.R p / f.S p
  let B := fun p : ℝ × ℝ => (f.T p / f.S p) / f.speed
  let U := fun p : ℝ × ℝ =>
    ((f.R p + p.1 * (f.C p + f.E p))*f.S p - p.1*f.R p*(2*f.R p)) / f.S p^2
  let W := fun p : ℝ × ℝ =>
    ((f.speed*(p.1*f.C p - f.R p - p.1*f.E p))*f.S p -
      f.T p*(2*f.speed*p.1*f.T p)) / f.S p^2 / f.speed
  have cs := f.cs
  have cr := f.cr
  have ct := f.ct
  have cc := f.cc
  have ce := f.ce
  have nz : ∀ p, f.S p ^ 2 ≠ 0 := fun p => pow_ne_zero _ (f.nz p)
  have hu : Continuous U := by
    unfold U
    exact Continuous.div (by fun_prop) (by fun_prop) nz
  have hw : Continuous W := by
    unfold W
    exact (Continuous.div (by fun_prop) (by fun_prop) nz).div_const _
  have ha : ∀ r θ, HasDerivAt (fun q => A (q,θ)) (U (r,θ)) r := by
    intro r θ
    have h :=
      (((hasDerivAt_id' r).mul (f.rr r θ)).div (f.sr r θ) (f.nz (r,θ)))
    simp only [one_mul, Pi.mul_apply] at h
    exact h
  have hb : ∀ r θ, HasDerivAt (fun φ => B (r,φ)) (W (r,θ)) θ := by
    intro r θ
    exact ((f.tt r θ).div (f.st r θ) (f.nz (r,θ))).div_const _
  have he : ∀ r θ, 2*r*(f.S (r,θ)*f.C (r,θ) - f.R (r,θ)^2 - f.T (r,θ)^2) /
      f.S (r,θ)^2 = U (r,θ) + W (r,θ) := by
    intro r θ
    simp only [U,W]
    have hn := f.nz (r,θ)
    have hh := f.hs
    field_simp
    ring
  unfold disk
  simp_rw [he]
  rw [polar_green A B U W hu hw ha hb (by simp [A]) (by intro r; simp [B, f.period])]
  simp [A]
/-- The Gram expression in the disk integral is the squared complex
    determinant of the value and radial derivative columns. -/
theorem gram (p v : V) :
    size p * size v - dot p v ^ 2 - dot p (Complex.I • v) ^ 2 =
      Complex.normSq (p.1*v.2 - p.2*v.1) := by
  simp only [size, dot, Prod.smul_fst, Prod.smul_snd, smul_eq_mul,
    Complex.normSq_apply, Complex.sub_re, Complex.sub_im, Complex.mul_re,
    Complex.mul_im, Complex.I_re, Complex.I_im]
  ring

/-- The disk integral converges to m on *every* strictly intermediate
    ramified scale. Only punctured parameters require regular polar data.
    The two trace equations identify the normalized frame on the boundary. -/
theorem newton_disk (I : Finset ℕ) (c : ℕ → ℝ → V) (w : ℝ → ℂ) (ν : ℕ → ℕ)
    {m l L : ℕ} (hm : m ∈ I) (hν : ν m = 0) (hn : c m 0 ≠ 0)
    (hc : ∀ j ∈ I, Continuous (c j)) (hw : Continuous w) (hw' : ∀ θ, w θ ≠ 0)
    (hl : 0 < l) (hr : l < L) (face : ∀ j ∈ I, L*m ≤ ν j + L*j)
    (f : ℝ → Polar)
    (traceEq : ∀ᶠ t in 𝓝[≠] (0:ℝ), ∀ θ,
      let k := fun j => ν j + l*j - l*m
      let F := val I c w k (t,θ)
      let D := euler I c w k (t,θ)
      (f t).S (1,θ) = size F ∧ (f t).R (1,θ) = dot F D) :
    Tendsto (fun t => disk (f t)) (𝓝[≠] (0:ℝ)) (𝓝 (m:ℝ)) := by
  have hh := newton_flux I c w ν hm hν hn hc hw hw' hl hr face
  apply (hh.mono_left nhdsWithin_le_nhds).congr'
  filter_upwards [traceEq] with t ht
  rw [disk_eq]
  apply intervalIntegral.integral_congr
  intro θ _
  have h := ht θ
  dsimp only
  rw [h.1, h.2]

end Hierarchy

#print axioms Hierarchy.positive
#print axioms Hierarchy.dot_smul
#print axioms Hierarchy.boundary_limit
#print axioms Hierarchy.monomial_flux
#print axioms Hierarchy.strict_weight
#print axioms Hierarchy.newton_flux
#print axioms Hierarchy.split_charge
#print axioms Hierarchy.exclusive_limit
#print axioms Hierarchy.conserve
#print axioms Hierarchy.polar_green
#print axioms Hierarchy.disk_eq
#print axioms Hierarchy.gram
#print axioms Hierarchy.newton_disk
namespace Hierarchy.KP

/- v = s³, y = u², d = u³/v. The projected pair is (fg, fg' - gf')
   with g = f - x f'. -/
def tau (v y x : ℂ) := x^4 + 12*y*x^2 + 2*v*x + 12*y^2
def fx (v y x : ℂ) := 4*x^3 + 24*y*x + 2*v
def jet (v y x : ℂ) : V :=
  let f := tau v y x
  let g := f - x * fx v y x
  (f*g, f*(-x*(12*x^2+24*y)) - g * fx v y x)

def P (d z : ℂ) := -6*z^5 - 24*z^3 + 24*z + d*(-3*z^8 - 48*z^6 - 168*z^4 + 144)
def Q (d z : ℂ) := -18*z^4 - 24*z^2 - 24 + d*(-48*z^5 - 192*z^3 - 576*z)
def Px (d z : ℂ) := -30*z^4 - 72*z^2 + 24 + d*(-24*z^7 - 288*z^5 - 672*z^3)
def Qx (d z : ℂ) := -72*z^3 - 48*z + d*(-240*z^4 - 576*z^2 - 576)

theorem inner_scale (v u d z : ℂ) (hd : d*v = u^3) :
    jet v (u^2) (u*z) = (v*u^5 * P d z, v*u^4 * Q d z) := by
  ext1
  · simp only [jet, tau, fx, P]
    linear_combination (u^5*(-3*z^8 - 48*z^6 - 168*z^4 + 144)) * hd.symm
  · simp only [jet, tau, fx, Q]
    linear_combination (u^4*(-48*z^5 - 192*z^3 - 576*z)) * hd.symm

theorem simple (a : ℂ) (h : Q 0 a = 0) : P 0 a ≠ 0 ∧ Qx 0 a ≠ 0 := by
  have h1 : (-5*a^3/256 - 7*a/384)*P 0 a + (5*a^4/768 + 3*a^2/128 - 1/24)*Q 0 a = 1 := by
    unfold P Q
    ring
  have h2 : (-a^3/128 + a/192)*Qx 0 a + (a^2/32 - 1/24)*Q 0 a = 1 := by
    unfold Qx Q
    ring
  constructor
  · intro he; simp [he, h] at h1
  · intro he; simp [he, h] at h2

def slope (d a z : ℂ) :=
  -18*(z^3 + z^2*a + z*a^2 + a^3) - 24*(z+a) +
  d*(-48*(z^4 + z^3*a + z^2*a^2 + z*a^3 + a^4) - 192*(z^2 + z*a + a^2) - 576)

def frame (d a u w : ℂ) : V := (P d (a+u*w), w*slope d a (a+u*w))
def radial (d a u w : ℂ) : V := (u*w*Px d (a+u*w), w*Qx d (a+u*w))

/-- Center on an actual root. The affine chart has radius u² in x. -/
theorem resolve (v u d a w : ℂ) (hd : d*v = u^3) (ha : Q d a = 0) :
    jet v (u^2) (u*a + u^2*w) = (v*u^5) • frame d a u w := by
  have hs : Q d (a+u*w) = u*w*slope d a (a+u*w) := by
    have hh : Q d (a+u*w) - Q d a = u*w*slope d a (a+u*w) := by
      unfold Q slope
      ring
    rwa [ha, sub_zero] at hh
  rw [show u*a+u^2*w = u*(a+u*w) by ring, inner_scale _ _ _ _ hd, hs]
  ext1 <;> simp only [frame, Prod.smul_fst, Prod.smul_snd, smul_eq_mul]
  ring

/-- Exact limit of the first-jet boundary flux on inner circles of any
    fixed scaled radius. d and u tend to zero, a is the moving center. -/
theorem profile {d a u w : ℝ → ℂ} (hd : Continuous d) (ha : Continuous a)
    (hu : Continuous u) (hw : Continuous w) (hd0 : d 0 = 0) (hu0 : u 0 = 0)
    (h : Q 0 (a 0) = 0) {C : ℝ} (hc : ∀ θ, Complex.normSq (w θ) = C) :
    Tendsto (boundary (fun p => frame (d p.1) (a p.1) (u p.1) (w p.2))
      (fun p => radial (d p.1) (a p.1) (u p.1) (w p.2))) (𝓝 0)
      (𝓝 (C * Complex.normSq (Qx 0 (a 0)) /
        (Complex.normSq (P 0 (a 0)) + C * Complex.normSq (Qx 0 (a 0))))) := by
  let F := fun p : ℝ × ℝ => frame (d p.1) (a p.1) (u p.1) (w p.2)
  let D := fun p : ℝ × ℝ => radial (d p.1) (a p.1) (u p.1) (w p.2)
  have hf : Continuous F := by unfold F frame P slope; fun_prop
  have hr : Continuous D := by unfold D radial Px Qx; fun_prop
  have hs : slope 0 (a 0) (a 0) = Qx 0 (a 0) := by unfold slope Qx; ring
  have hf0 : ∀ θ, F (0,θ) = (P 0 (a 0), w θ * Qx 0 (a 0)) := by
    intro θ; simp [F, frame, hd0, hu0, hs]
  have hr0 : ∀ θ, D (0,θ) = (0, w θ * Qx 0 (a 0)) := by
    intro θ; simp [D, radial, hd0, hu0]
  have nz : ∀ θ ∈ Set.uIcc (0:ℝ) 1, F (0,θ) ≠ 0 := by
    intro θ _ he
    rw [hf0] at he
    exact (simple _ h).1 (congrArg Prod.fst he)
  have hk : ∀ θ, dot (F (0,θ)) (D (0,θ)) / size (F (0,θ)) =
      C * Complex.normSq (Qx 0 (a 0)) /
      (Complex.normSq (P 0 (a 0)) + C * Complex.normSq (Qx 0 (a 0))) := by
    intro θ
    rw [hf0, hr0, ← hc θ, ← Complex.normSq_mul]
    simp only [size, dot, Complex.zero_re, Complex.zero_im, Complex.normSq_apply,
      mul_zero, zero_add, add_assoc]
  have lim := boundary_limit hf hr nz
  unfold boundary at lim
  simp_rw [hk] at lim
  simp only [intervalIntegral.integral_const, sub_zero, one_smul] at lim
  exact lim

end Hierarchy.KP

#print axioms Hierarchy.KP.inner_scale
#print axioms Hierarchy.KP.simple
#print axioms Hierarchy.KP.resolve
#print axioms Hierarchy.KP.profile
namespace Hierarchy.KP

theorem derivatives (d z : ℂ) :
    HasDerivAt (P d) (Px d z) z ∧ HasDerivAt (Q d) (Qx d z) z := by
  have h := hasDerivAt_id' z
  have h2 := hasDerivAt_pow 2 z
  have h3 := hasDerivAt_pow 3 z
  have h4 := hasDerivAt_pow 4 z
  have h5 := hasDerivAt_pow 5 z
  have h6 := hasDerivAt_pow 6 z
  have h8 := hasDerivAt_pow 8 z
  constructor
  · have hp := (((h5.const_mul (-6)).sub (h3.const_mul 24)).add (h.const_mul 24)).add
      (((((h8.const_mul (-3)).sub (h6.const_mul 48)).sub (h4.const_mul 168)).add_const
        144).const_mul d)
    convert hp using 1
    · funext y
      rfl
    unfold Px
    ring
  · have hq := (((h4.const_mul (-18)).sub (h2.const_mul 24)).sub_const 24).add
      ((((h5.const_mul (-48)).sub (h3.const_mul 192)).sub (h.const_mul 576)).const_mul d)
    convert hq using 1
    · funext y
      rfl
    unfold Qx
    ring

end Hierarchy.KP
#print axioms Hierarchy.KP.derivatives
