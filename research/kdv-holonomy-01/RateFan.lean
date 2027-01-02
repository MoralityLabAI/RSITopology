import Resolution

/- The asymptotic rate on a monomial chart is determined by its two
   rays. The support count uses the first exponent in each residue. -/
set_option autoImplicit false
noncomputable section
open Finset Filter Topology
namespace RateFan

variable {ι : Type} [Fintype ι]

def volume (a : ι → ℚ) : ℚ := ∑ i, max 0 (a i)

/-- The live exponents in one residue class have integer offsets from
    the first one. A dense list occupies the whole interval up to rounding. -/
theorem count (a : ℚ) (S : Finset ℕ)
    (sub : ∀ i ∈ S, (i:ℚ) < a) :
    (S.card:ℚ) ≤ max 0 a+1 := by
  have le : S ⊆ range ⌈a⌉₊ := by
    intro i hi
    exact mem_range.mpr (Nat.lt_ceil.mpr (sub i hi))
  have h := card_le_card le
  rw [card_range] at h
  have h' : (S.card:ℚ) ≤ ⌈a⌉₊ := by exact_mod_cast h
  rcases le_total 0 a with ha|ha
  · exact h'.trans ((Nat.ceil_lt_add_one ha).le.trans (by rw [max_eq_right ha]))
  · simp [Nat.ceil_eq_zero.mpr ha] at h'
    simp [h',max_eq_left ha]

theorem dense (a : ℚ) : max 0 a ≤ ((range ⌈a⌉₊).card:ℚ) := by
  rw [card_range]
  exact max_le (by positivity) (Nat.le_ceil _)

theorem support (a : ι → ℚ) (S : ι → Finset ℕ)
    (h : ∀ i, ∀ j ∈ S i, (j:ℚ) < a i) :
    (∑ i, ((S i).card:ℚ)) ≤ volume a + Fintype.card ι := by
  have hle := sum_le_sum (s:=univ) (fun i _ => count (a i) (S i) (h i))
  simpa [volume,sum_add_distrib] using hle

theorem convex (a b : ι → ℚ) {x y : ℚ} (hx : 0 ≤ x) (hy : 0 ≤ y) :
    volume (fun i => x*a i+y*b i) ≤ x*volume a+y*volume b := by
  unfold volume
  rw [mul_sum,mul_sum,← sum_add_distrib]
  apply sum_le_sum
  intro i _
  exact max_le (add_nonneg (mul_nonneg hx (le_max_left _ _))
    (mul_nonneg hy (le_max_left _ _)))
    (add_le_add (mul_le_mul_of_nonneg_left (le_max_right _ _) hx)
      (mul_le_mul_of_nonneg_left (le_max_right _ _) hy))

theorem upper (a b : ι → ℚ) {x y R u v H d : ℚ} (hx : 0 ≤ x) (hy : 0 ≤ y)
    (hu : volume a ≤ R*u) (hv : volume b ≤ R*v)
    (edges : H ≤ volume (fun i => x*a i+y*b i)+d) :
    H ≤ R*(x*u+y*v)+d := by
  linarith [convex a b hx hy,mul_le_mul_of_nonneg_left hu hx,mul_le_mul_of_nonneg_left hv hy]

/-- Along translated lattice points, the negative contributions from
    the fixed interior offset cost a constant independent of N. -/
theorem translated (a q : ι → ℚ) (N : ℕ) :
    N*volume a ≤ volume (fun i => N*a i+q i)+volume (fun i => -q i) := by
  unfold volume
  rw [mul_sum,← sum_add_distrib]
  apply sum_le_sum
  intro i _
  rcases le_total 0 (a i) with h|h
  · rw [max_eq_right h]
    linarith [le_max_right 0 (N*a i+q i),le_max_right 0 (-q i)]
  · rw [max_eq_left h,mul_zero]
    exact add_nonneg (le_max_left _ _) (le_max_left _ _)

/-- Sharpness against *any* additive constant. B is linear on this cone.
    Realization is only needed on one sequence approaching the maximizing ray. -/
theorem sharp (a q : ι → ℚ) (H : ℕ → ℚ) {u v R : ℚ}
    (realize : ∀ N : ℕ, volume (fun i => N*a i+q i) ≤ H N)
    (better : R*u < volume a) (C : ℚ) :
    ∃ N : ℕ, R*(N*u+v)+C < H N := by
  have hp := sub_pos.mpr better
  obtain ⟨N,hN⟩ := exists_nat_gt ((C+R*v+volume (fun i => -q i))/(volume a-R*u))
  have big := (div_lt_iff₀ hp).mp hN
  exact ⟨N,by linarith [translated a q N,realize N]⟩

theorem cubic_limit (A C : ℕ) :
    Tendsto (fun L : ℕ => (3*(L:ℝ)+A)/(L+C)) atTop (𝓝 3) := by
  have grow : Tendsto (fun L : ℕ => (L:ℝ)+C) atTop atTop :=
    tendsto_atTop_mono (fun _ => by linarith [Nat.cast_nonneg (α:=ℝ) C])
      tendsto_natCast_atTop_atTop
  have zero : Tendsto (fun L : ℕ => ((A:ℝ)-3*C)/(L+C)) atTop (𝓝 0) :=
    tendsto_const_nhds.div_atTop grow
  have lim := zero.const_add (3:ℝ)
  rw [add_zero] at lim
  apply lim.congr'
  filter_upwards [eventually_gt_atTop 0] with L h
  have ne : (L:ℝ)+C ≠ 0 := by positivity
  field_simp
  ring

end RateFan
