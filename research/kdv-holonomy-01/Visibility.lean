import Descent

/- Completeness for finite Puiseux centers. Terms of a center strictly
   below the target radius exponent are listed in increasing order. -/
set_option autoImplicit false
noncomputable section
open Polynomial
namespace Resolution

def Pure (p : Pair) (m : ℕ) : Prop :=
  coeffs p m ≠ 0 ∧ ∀ j, j ≠ m → coeffs p j = 0

theorem pure_dim {p : Pair} {m : ℕ} (h : Pure p m) :
    dimension (reduced p) = 0 := by
  have hp : p ≠ 0 := by
    intro hz
    exact h.1 (by rw [hz]; simp [coeffs])
  have hw : m ≤ weight p 0 := by
    apply (order_iff hp 0 m).mpr
    intro j hj
    simpa [move] using h.2 j hj.ne
  have hc : weight p 0 ≤ (common p).natDegree := by
    have hi := natDegree_le_of_dvd (pow_rootMultiplicity_dvd (common p) 0) (common_ne hp)
    rw [natDegree_pow,natDegree_X_sub_C,Nat.mul_one] at hi
    exact hi
  have le : dimension p ≤ m := by
    refine max_le (natDegree_le_iff_coeff_eq_zero.mpr ?_)
      (natDegree_le_iff_coeff_eq_zero.mpr ?_)
    · exact fun j hj => congrArg Prod.fst (h.2 j hj.ne')
    · exact fun j hj => congrArg Prod.snd (h.2 j hj.ne')
  have hb := budget hp
  rw [weight_sum] at hb
  omega

theorem pure_no_hole {p : Pair} {m : ℕ} (h : Pure p m) (a : ℂ) (ha : a ≠ 0 ∨ m = 0) :
    weight p a = 0 := by
  have ev : ∀ q : ℂ[X], (∀ j, j ≠ m → q.coeff j = 0) → q.eval a = 0 → q.coeff m = 0 := by
    intro q hm hq
    have he : q = C (q.coeff m)*X^m := by
      ext j
      rw [coeff_C_mul_X_pow]
      split
      · next eq => rw [eq]
      · next ne => exact hm j ne
    conv_lhs at hq => rw [he]
    rw [eval_mul,eval_C,eval_pow,eval_X] at hq
    have hn : a^m ≠ 0 := by
      rcases ha with hn|rfl
      · exact pow_ne_zero _ hn
      · simp
    exact (mul_eq_zero.mp hq).resolve_right hn
  have hp : p ≠ 0 := by intro hz; exact h.1 (by rw [hz]; simp [coeffs])
  by_contra! hn
  have hv := (order_iff hp a 1).mp (Nat.one_le_iff_ne_zero.mpr hn) 0 zero_lt_one
  simp only [coeffs,move,taylor_coeff_zero] at hv
  exact h.1 (Prod.ext
    (ev _ (fun j hj => congrArg Prod.fst (h.2 j hj)) (congrArg Prod.fst hv))
    (ev _ (fun j hj => congrArg Prod.snd (h.2 j hj)) (congrArg Prod.snd hv)))

namespace Series
variable {G : Series} {m : ℕ} {r A b c u : ℚ} {p : Pair}

theorem below_empty (G : Series) (r A : ℚ) :
    (∀ w < A, G.slice r w = 0) ↔
      ∀ (j : ℕ) (v : ℚ), G.c j v ≠ 0 → A ≤ v+j*r := by
  constructor
  · intro h j v hv
    by_contra! lt
    have eq := G.slice_coeff r (v+j*r) j
    rw [h _ lt,add_sub_cancel_right] at eq
    exact hv (by rw [← eq]; simp [coeffs])
  · intro h w hw
    apply ext_pair
    intro j
    rw [slice_coeff]
    have hz : G.c j (w-j*r) = 0 := by
      by_contra hn
      linarith [h _ _ hn]
    rw [hz]
    simp [coeffs]
    rfl

theorem front_unique {q : Pair} {v : ℚ} (h : G.Front b u p) (h' : G.Front b v q) :
    p = q := by
  rcases lt_trichotomy u v with lt|eq|gt
  · exact (h.2.2 (h.2.1.symm.trans (h'.1 u lt))).elim
  · rw [← h.2.1,← h'.2.1,eq]
  · exact (h'.2.2 (h'.2.1.symm.trans (h.1 v gt))).elim

/-- At a strict intermediate exponent the initial vector is a single
    nonzero monomial. For a regular point this holds at all deeper radii. -/
theorem between (hp : G.Pivot m r A) (hr : r < b)
    (future : m = 0 ∨ ∃ L, b < L ∧ ∀ w < A+m*L, G.slice L w = 0) :
    ∃ q, G.Front b (A+m*b) q ∧ Pure q m := by
  have order : ∀ (j : ℕ) (v : ℚ), G.c j v ≠ 0 →
      A+m*b ≤ v+j*b ∧ (A+m*b = v+j*b → j = m) := by
    intro j v hv
    have ge := (below_empty _ _ _).mp hp.empty j v hv
    rcases lt_trichotomy j m with lt|eq|gt
    · rcases future with hz|⟨L,bl,hem⟩
      · omega
      have gh := (below_empty _ _ _).mp hem j v hv
      have lt' : (j:ℚ) < m := by exact_mod_cast lt
      have hh : A+m*b < v+j*b := by linarith [mul_pos (sub_pos.mpr lt') (sub_pos.mpr bl)]
      exact ⟨hh.le,fun e => (hh.ne e).elim⟩
    · subst j
      exact ⟨by linarith, fun _ => rfl⟩
    · have gt' : (m:ℚ) < j := by exact_mod_cast gt
      have hh : A+m*b < v+j*b := by linarith [mul_pos (sub_pos.mpr gt') (sub_pos.mpr hr)]
      exact ⟨hh.le,fun e => (hh.ne e).elim⟩
  have first : coeffs (G.slice b (A+m*b)) m ≠ 0 := by
    have hz := hp.first
    rw [G.slice_coeff,add_sub_cancel_right] at hz ⊢
    exact hz
  refine ⟨_,⟨(below_empty _ _ _).mpr (fun j v hv => (order j v hv).1),rfl,?_⟩,first,?_⟩
  · intro eq; exact first (by rw [eq]; simp [coeffs])
  · intro j ne
    rw [G.slice_coeff]
    by_contra hn
    exact ne ((order _ _ hn).2 (by ring))

/-- All truncated Puiseux centers followed by the target zoom. -/
inductive Zoom (b : ℚ) (p : Pair) : Series → ℚ → Prop where
  | stop {G : Series} {r u : ℚ} (lt : r < b) (h : G.Front b u p) : Zoom b p G r
  | add {G : Series} {r c : ℚ} (a : ℂ) (ha : a ≠ 0) (lt : r < c) (next : Zoom b p (G.shift a c) c) :
      Zoom b p G r

theorem regular (hz : Zoom b p G r) (hp : G.Pivot 0 r A) :
    dimension (reduced p) = 0 := by
  induction hz generalizing A with
  | stop lt h =>
    obtain ⟨_,hf,hq⟩ := between hp lt (.inl rfl)
    rw [front_unique h hf]
    exact pure_dim hq
  | add a ha lt _ ih =>
    obtain ⟨_,hf,hq⟩ := between hp lt (.inl rfl)
    have pivot := Series.recenter _ hf a
    rw [pure_no_hole hq a (.inl ha)] at pivot
    exact ih pivot
end Series

namespace State
open Series
variable {d B : ℕ}

/-- A chart is present at this node or below one of its actual children. -/
inductive Found (b : ℚ) (p : Pair) : State d B → Prop where
  | here (s : State d B) (hb : b = s.edge.b) (hp : p = s.p) : Found b p s
  | down (s : State d B) (a : s.Child) (h : Found b p (s.child a)) : Found b p s

/-- Every nonconstant zoom with a finite Puiseux center occurs at its
    stated radius and with the same initial pair, prior to reduction. -/
theorem exhaustive {b : ℚ} {p : Pair} (s : State d B)
    (hz : Zoom b p s.G s.r) (pos : 0 < dimension (reduced p)) : Found b p s := by
  revert hz
  induction s using (terminates (d:=d) (B:=B)).induction with
  | h s ih =>
    intro hz
    have follow : ∀ a : ℂ, Zoom b p (s.G.shift a s.edge.b) s.edge.b → Found b p s := by
      intro a tail
      by_cases ha : a ∈ holes s.p
      · let i : s.Child := ⟨a,ha⟩
        exact .down s i (ih _ ⟨i,rfl⟩ tail)
      · have wh : weight s.p a = 0 := by
          rw [weight,← count_roots]
          exact Multiset.count_eq_zero.mpr (fun h => ha (Multiset.mem_toFinset.mpr h))
        have pivot := Series.recenter _ s.front a
        rw [wh] at pivot
        exact (pos.ne' (regular tail pivot)).elim
    have earlier : ∀ c : ℚ, s.r < c → c < s.edge.b →
        ∃ q, s.G.Front c (s.A+s.m*c) q ∧ Pure q s.m := by
      intro c hr hb
      exact between s.pivot hr (.inr ⟨_,hb,s.front.1⟩)
    cases hz with
    | stop lt hf =>
      rcases lt_trichotomy b s.edge.b with small|eq|large
      · obtain ⟨q,hq,pure⟩ := earlier _ lt small
        exact (pos.ne' (by rw [front_unique hf hq]; exact pure_dim pure)).elim
      · exact .here s eq (front_unique hf (by rw [eq]; exact s.front))
      · apply follow 0
        rw [shift_zero]
        exact .stop large hf
    | @add _ _ c a ha lt next =>
      rcases lt_trichotomy c s.edge.b with small|eq|large
      · obtain ⟨q,hq,pure⟩ := earlier _ lt small
        have pivot := Series.recenter _ hq a
        rw [pure_no_hole pure a (.inl ha)] at pivot
        exact (pos.ne' (regular next pivot)).elim
      · subst c; exact follow a next
      · apply follow 0
        rw [shift_zero]
        exact .add a ha large next
end State
end Resolution
