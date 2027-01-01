import Mathlib.Analysis.Complex.Polynomial.Basic
import Mathlib.Algebra.Polynomial.Derivative
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/- Absolute exponents are measured in units of the input parameter t.
   Before a zoom, e is a denominator for the *center*, not for the radius. -/
set_option autoImplicit false
noncomputable section
open Polynomial
namespace Resolution

def Spaced (p : ℂ[X]) (q : ℕ) : Prop :=
  ∀ i j : ℕ, i < j → p.coeff i ≠ 0 → p.coeff j ≠ 0 → i + q ≤ j

def lower (p : ℂ[X]) : ℂ[X] := X * derivative p - C (p.natDegree : ℂ) * p

theorem lower_coeff (p : ℂ[X]) (j : ℕ) :
    (lower p).coeff j = p.coeff j * ((j:ℂ) - p.natDegree) := by
  unfold lower
  rw [coeff_sub, coeff_C_mul]
  cases j with
  | zero => rw [coeff_X_mul_zero, Nat.cast_zero]; ring
  | succ j => rw [coeff_X_mul, coeff_derivative, Nat.cast_succ]; ring

theorem lower_dvd (p : ℂ[X]) (a : ℂ) (n : ℕ)
    (h : (X - C a)^(n+1) ∣ p) : (X - C a)^n ∣ lower p := by
  have h0 : (X - C a)^n ∣ p := dvd_trans (pow_dvd_pow _ (Nat.le_succ _)) h
  have hd : (X - C a)^n ∣ derivative p := by
    obtain ⟨w,rfl⟩ := h
    rw [derivative_mul, derivative_pow, Nat.add_sub_cancel]
    apply dvd_add
    · exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_left (dvd_mul_left _ _) _) _
    · exact dvd_mul_of_dvd_left (pow_dvd_pow _ (Nat.le_succ _)) _
  exact dvd_sub (dvd_mul_of_dvd_right hd _) (dvd_mul_of_dvd_right h0 _)

theorem lower_ne_zero {p : ℂ[X]} {a : ℂ} (hp : p ≠ 0) (ha : a ≠ 0)
    (hz : (X - C a) ∣ p) : lower p ≠ 0 := by
  intro he
  have mono : p = C p.leadingCoeff * X ^ p.natDegree := by
    ext j
    rw [coeff_C_mul_X_pow]
    split
    · next h => rw [h, coeff_natDegree]
    · next h =>
        have eq := lower_coeff p j
        rw [he, coeff_zero] at eq
        exact (mul_eq_zero.mp eq.symm).resolve_right (sub_ne_zero.mpr (by exact_mod_cast h))
  have ev : p.eval a = 0 := by
    obtain ⟨v,hv⟩ := hz
    rw [hv, eval_mul, eval_sub, eval_X, eval_C, sub_self, zero_mul]
  conv_lhs at ev => rw [mono]
  rw [eval_mul, eval_C, eval_pow, eval_X] at ev
  exact mul_ne_zero (leadingCoeff_ne_zero.mpr hp) (pow_ne_zero _ ha) ev

/-- At a nonzero center a root of multiplicity n costs at least q*n
    degrees when distinct supported indices are spaced by at least q. -/
theorem sparse_multiplicity (q n : ℕ) (p : ℂ[X]) (a : ℂ) (hp : p ≠ 0) (ha : a ≠ 0)
    (h : (X - C a)^n ∣ p) (hs : Spaced p q) : q*n ≤ p.natDegree := by
  induction n generalizing p with
  | zero => simp
  | succ n ih =>
    have hd : X - C a ∣ p := dvd_trans (dvd_pow_self _ (Nat.succ_ne_zero n)) h
    have hn := lower_ne_zero hp ha hd
    have impl : ∀ j, (lower p).coeff j ≠ 0 → p.coeff j ≠ 0 := by
      intro j hj
      rw [lower_coeff] at hj
      exact left_ne_zero_of_mul hj
    have sp : Spaced (lower p) q :=
      fun i j hij hi hj => hs i j hij (impl i hi) (impl j hj)
    have hrec := ih (lower p) hn (lower_dvd p a n h) sp
    have hl : (lower p).coeff (lower p).natDegree ≠ 0 := leadingCoeff_ne_zero.mpr hn
    have lt : (lower p).natDegree < p.natDegree := by
      by_contra! hh
      rcases hh.eq_or_lt with eq | gt
      · rw [lower_coeff, eq, sub_self, mul_zero] at hl
        exact hl rfl
      · exact impl _ hl (coeff_eq_zero_of_natDegree_lt gt)
    have gap := hs _ _ lt (impl _ hl) (leadingCoeff_ne_zero.mpr hp)
    rw [Nat.mul_succ]
    exact le_trans (Nat.add_le_add_right hrec q) gap

/-- Membership in the center's exponent lattice, expressed without rounding. -/
def Grid (e : ℕ) (b : ℚ) : Prop := ∃ k : ℕ, (e:ℚ)*b = k

/-- Data of a joint Newton face at absolute scale b after translating to
    a center on the 1/e lattice. m is the incoming multiplicity. -/
structure Face (m e : ℕ) where
  b : ℚ
  pos : 0 < b
  left : ℂ[X]
  right : ℂ[X]
  degree : max left.natDegree right.natDegree = m
  lattice : ∀ j, left.coeff j ≠ 0 ∨ right.coeff j ≠ 0 →
    Grid e (((m:ℚ) - j)*b)
  tie : ∃ j, j < m ∧ (left.coeff j ≠ 0 ∨ right.coeff j ≠ 0)

namespace Face
variable {m e : ℕ} (F : Face m e)

theorem gap {i j : ℕ} (lt : i < j)
    (hi : F.left.coeff i ≠ 0 ∨ F.right.coeff i ≠ 0)
    (hj : F.left.coeff j ≠ 0 ∨ F.right.coeff j ≠ 0) : Grid (e*(j-i)) F.b := by
  obtain ⟨k,hk⟩ := F.lattice i hi
  obtain ⟨l,hl⟩ := F.lattice j hj
  have hle : l ≤ k := by
    have hi' : (i:ℚ) ≤ j := by exact_mod_cast lt.le
    have le : (l:ℚ) ≤ k := by
      rw [← hk, ← hl]
      exact mul_le_mul_of_nonneg_left
        (mul_le_mul_of_nonneg_right (sub_le_sub_left hi' _) F.pos.le) (by positivity)
    exact_mod_cast le
  refine ⟨k-l, ?_⟩
  rw [Nat.cast_mul, Nat.cast_sub lt.le, Nat.cast_sub hle, ← hk, ← hl]
  ring

theorem top : ∃ p : ℂ[X], p ≠ 0 ∧ p.natDegree = m ∧ (p = F.left ∨ p = F.right) := by
  obtain ⟨j,hj,_⟩ := F.tie
  rcases max_choice F.left.natDegree F.right.natDegree with hl|hr
  · have he := hl.symm.trans F.degree
    exact ⟨F.left, fun hz => by simp [hz] at he; omega, he, Or.inl rfl⟩
  · have he := hr.symm.trans F.degree
    exact ⟨F.right, fun hz => by simp [hz] at he; omega, he, Or.inr rfl⟩

theorem mesh : ∃ q : ℕ, 0 < q ∧ Grid (e*q) F.b ∧ q ≤ m ∧
    Spaced F.left q ∧ Spaced F.right q := by
  classical
  obtain ⟨j,hj,hc⟩ := F.tie
  obtain ⟨p,hp,hm,hor⟩ := F.top
  have high : p.coeff m ≠ 0 := hm ▸ (leadingCoeff_ne_zero.mpr hp :
    p.coeff p.natDegree ≠ 0)
  have hg := F.gap hj hc (by rcases hor with rfl|rfl; exact Or.inl high; exact Or.inr high)
  have ex : ∃ q : ℕ, 0 < q ∧ Grid (e*q) F.b := ⟨m-j, by omega, hg⟩
  have hs := Nat.find_spec ex
  have hgap : ∀ i j, i < j →
      (F.left.coeff i ≠ 0 ∨ F.right.coeff i ≠ 0) →
      (F.left.coeff j ≠ 0 ∨ F.right.coeff j ≠ 0) → i + Nat.find ex ≤ j := by
    intro i j lt a b
    have := Nat.find_min' ex (m := j-i) ⟨by omega, F.gap lt a b⟩
    omega
  exact ⟨Nat.find ex, hs.1, hs.2, le_trans (Nat.find_min' ex (m := m-j) ⟨by omega,hg⟩)
    (Nat.sub_le m j), fun _ _ l u v => hgap _ _ l (.inl u) (.inl v),
    fun _ _ l u v => hgap _ _ l (.inr u) (.inr v)⟩
end Face

/-- A positive update uses a finer denominator. A zero-center update
    instead consumes at least one grid unit of the coefficient order. -/
def Charge (m e n f : ℕ) (b : ℚ) : Prop :=
  e ≤ f ∧ f*n ≤ e*m ∧ (Grid f b ∨ (f = e ∧ 1 ≤ (e:ℚ)*(m-n:ℚ)*b))

theorem Face.unit {m e : ℕ} (F : Face m e) (he : 0 < e) :
    1 ≤ (e:ℚ)*m*F.b := by
  obtain ⟨q, hq, ⟨k,hk⟩, qm, _⟩ := F.mesh
  have hk0 : 0 < k := by
    have : 0 < (k:ℚ) := by rw [← hk]; exact mul_pos (by positivity) F.pos
    exact_mod_cast this
  rw [Nat.cast_mul] at hk
  have hk1 : 1 ≤ (k:ℚ) := by exact_mod_cast hk0
  rw [← hk] at hk1
  exact hk1.trans (mul_le_mul_of_nonneg_right
    (mul_le_mul_of_nonneg_left (by exact_mod_cast qm) (by positivity)) F.pos.le)

theorem Face.finish {m e : ℕ} (F : Face m e) : ∃ f, Charge m e 1 f F.b := by
  obtain ⟨q,hq,hg,hqm,_⟩ := F.mesh
  exact ⟨e*q, Nat.le_mul_of_pos_right _ hq, by simpa using Nat.mul_le_mul_left e hqm, .inl hg⟩

theorem Face.branch {m e n : ℕ} (F : Face m e) (he : 0 < e)
    (a : ℂ) (hl : (X - C a)^n ∣ F.left) (hr : (X - C a)^n ∣ F.right) :
    ∃ f, Charge m e n f F.b ∧ e ∣ f ∧ (a = 0 ∨ Grid f F.b) := by
  by_cases ha : a = 0
  · subst a
    obtain ⟨j,hj,hc⟩ := F.tie
    have le : n ≤ j := by
      by_contra! lt
      have van : ∀ p : ℂ[X], (X - C (0:ℂ))^n ∣ p → p.coeff j = 0 := by
        intro p hp
        simp only [map_zero, sub_zero] at hp
        obtain ⟨u,rfl⟩ := hp
        exact coeff_X_pow_mul' u n j |>.trans (ite_eq_right (by omega))
      exact hc.elim (fun h => h (van _ hl)) (fun h => h (van _ hr))
    refine ⟨e, ⟨le_rfl, Nat.mul_le_mul_left e (le.trans hj.le), Or.inr ⟨rfl,?_⟩⟩,dvd_refl _,.inl rfl⟩
    obtain ⟨k,hk⟩ := F.lattice j hc
    have hj' : (j:ℚ) < m := by exact_mod_cast hj
    have kp : 0 < (k:ℚ) := by
      rw [← hk]
      exact mul_pos (by positivity) (mul_pos (sub_pos.mpr hj') F.pos)
    have kp' : 0 < k := by exact_mod_cast kp
    have kl : 1 ≤ (k:ℚ) := by exact_mod_cast kp'
    rw [← hk, ← mul_assoc] at kl
    exact kl.trans (mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_left (sub_le_sub_left (by exact_mod_cast le) _) (by positivity))
      F.pos.le)
  · obtain ⟨q,hq,hg,_,sl,sr⟩ := F.mesh
    obtain ⟨p,hp,hm,hor⟩ := F.top
    have cost : q*n ≤ m := by
      rw [← hm]
      rcases hor with rfl|rfl
      · exact sparse_multiplicity q n _ a hp ha hl sl
      · exact sparse_multiplicity q n _ a hp ha hr sr
    exact ⟨e*q, ⟨Nat.le_mul_of_pos_right _ hq,
      by rw [Nat.mul_assoc]; exact Nat.mul_le_mul_left e cost, .inl hg⟩,dvd_mul_right _ _,.inr hg⟩

/-- k counts steps charged to distinct lattice positions. The other
    steps are paid for by the rise in the unscaled coefficient order A. -/
def Credit (d h m e : ℕ) (b A : ℚ) : Prop :=
  0 < e ∧ 0 < m ∧ e*m ≤ d ∧ 0 ≤ b ∧
    ∃ k : ℕ, (k:ℚ) ≤ e*b ∧ (h:ℚ) + d ≤ d*A + m + k

theorem start {d : ℕ} (hd : 0 < d) : Credit d 0 d 1 0 0 := by
  exact ⟨by decide, hd, by simp, le_rfl, 0, by simp, by simp⟩

theorem advance {d h m e n f : ℕ} {b A : ℚ}
    (old : Credit d h m e b A) (F : Face m e) (hb : b < F.b)
    (hn : 0 < n) (chg : Charge m e n f F.b) :
    Credit d (h+1) n f F.b (A+((m:ℚ)-n)*F.b) := by
  obtain ⟨he,hm,hcap,hb0,k,hk,hcred⟩ := old
  obtain ⟨ef,fn,pay⟩ := chg
  have hnm : n ≤ m := Nat.le_of_mul_le_mul_left
    ((Nat.mul_le_mul_right n ef).trans fn) he
  have em : (e:ℚ)*m ≤ d := by exact_mod_cast hcap
  have nm : (n:ℚ) ≤ m := by exact_mod_cast hnm
  have eb : (k:ℚ) < f*F.b :=
    lt_of_le_of_lt hk (lt_of_lt_of_le (mul_lt_mul_of_pos_left hb (by positivity))
      (mul_le_mul_of_nonneg_right (by exact_mod_cast ef) F.pos.le))
  refine ⟨he.trans_le ef,hn,fn.trans hcap,F.pos.le,?_⟩
  rcases pay with ⟨j,hj⟩ | ⟨_,hz⟩
  · have kj : k < j := by rw [hj] at eb; exact_mod_cast eb
    refine ⟨k+1, ?_, ?_⟩
    · rw [hj]; exact_mod_cast Nat.succ_le_of_lt kj
    · have db : 1 ≤ (d:ℚ)*F.b :=
        (F.unit he).trans (mul_le_mul_of_nonneg_right em F.pos.le)
      push_cast
      linarith [mul_le_mul_of_nonneg_left db (sub_nonneg.mpr nm)]
  · refine ⟨k, eb.le, ?_⟩
    have dn := mul_le_mul_of_nonneg_left hz (Nat.cast_nonneg (α := ℚ) m)
    have h1 := mul_le_mul_of_nonneg_right em
      (mul_nonneg (sub_nonneg.mpr nm) F.pos.le)
    have np : 1 ≤ (n:ℚ) := by exact_mod_cast hn
    push_cast
    linarith

/-- B is the Bézout exponent in input-parameter units. This bound
    counts every edge, including bridges with a constant reduced map. -/
theorem depth_bound {d h m e B : ℕ} {b A : ℚ}
    (old : Credit d h m e b A) (F : Face m e) (hb : b < F.b)
    (cap : A + m*F.b ≤ (B:ℚ)) : h+1+d ≤ d*B+1 := by
  obtain ⟨f,chg⟩ := F.finish
  obtain ⟨_,_,fd,_,k,hk,hc⟩ := advance old F hb (by decide : 0 < 1) chg
  rw [Nat.mul_one] at fd
  have kl := hk.trans (mul_le_mul_of_nonneg_right
    (by exact_mod_cast fd : (f:ℚ) ≤ d) F.pos.le)
  have cu := mul_le_mul_of_nonneg_left cap (Nat.cast_nonneg (α := ℚ) d)
  have g : (h:ℚ)+1+d ≤ (d:ℚ)*B+1 := by push_cast at hc; linarith
  exact_mod_cast g
/-- One translated coefficient table. The entries in I are exactly the
    nonzero germs. ν is the order *before* scaling. -/
structure Table (m e : ℕ) (r A : ℚ) where
  I : Finset ℕ
  ν : ℕ → ℚ
  v : ℕ → ℂ × ℂ
  zero : 0 ∈ I
  peak : m ∈ I
  live : ∀ j ∈ I, v j ≠ 0
  grid : ∀ j ∈ I, Grid e (ν j)
  pivot : ν m = A
  below : ∀ j ∈ I, j < m → A + m*r < ν j + j*r
  above : ∀ j ∈ I, m < j → A + m*r ≤ ν j + j*r

def facePoly (I : Finset ℕ) (f : ℕ → ℂ) : ℂ[X] := ∑ j ∈ I, monomial j (f j)

theorem faceCoeff (I : Finset ℕ) (f : ℕ → ℂ) (j : ℕ) :
    (facePoly I f).coeff j = if j ∈ I then f j else 0 := by
  simp [facePoly, finsetSum_coeff, coeff_monomial]

/-- Construct the next face by minimization, including the tied coefficients.
    The constant entry supplies the upper bound on the normalization. -/
theorem next_face {m e : ℕ} {r A : ℚ} (T : Table m e r A) (hm : 0 < m) (hr : 0 ≤ r) :
    ∃ F : Face m e, r < F.b ∧ A + m*F.b ≤ T.ν 0 ∧
      (∀ j ∈ T.I, A + m*F.b ≤ T.ν j + j*F.b) ∧
      ∀ j, (F.left.coeff j, F.right.coeff j) =
        if j ∈ T.I ∧ T.ν j + j*F.b = A + m*F.b then T.v j else 0 := by
  let R := T.I.filter (· < m)
  let slope := fun j : ℕ => (T.ν j - A)/((m:ℚ)-j)
  obtain ⟨i,hi,hl⟩ := Finset.exists_min_image R slope
    ⟨0,Finset.mem_filter.mpr ⟨T.zero,hm⟩⟩
  obtain ⟨hi',him⟩ := Finset.mem_filter.mp hi
  let b := slope i
  have iden : 0 < (m:ℚ)-i := sub_pos.mpr (by exact_mod_cast him)
  have rb : r < b := by
    apply (lt_div_iff₀ iden).mpr
    linarith [T.below i hi' him]
  have ib : T.ν i + i*b = A + m*b := by
    have h : b*((m:ℚ)-i) = T.ν i - A := div_mul_cancel₀ _ iden.ne'
    linarith
  have all : ∀ j ∈ T.I, A + m*b ≤ T.ν j + j*b := by
    intro j hj
    rcases lt_trichotomy j m with lt|eq|gt
    · have den : 0 < (m:ℚ)-j := sub_pos.mpr (by exact_mod_cast lt)
      have h : b ≤ slope j := hl j (Finset.mem_filter.mpr ⟨hj,lt⟩)
      linarith [(le_div_iff₀ den).mp h]
    · simp [eq,T.pivot]
    · have lt : (m:ℚ) < j := by exact_mod_cast gt
      linarith [T.above j hj gt, mul_pos (sub_pos.mpr lt) (sub_pos.mpr rb)]
  let S := T.I.filter (fun j => T.ν j + j*b = A + m*b)
  let p := facePoly S (fun j => (T.v j).1)
  let q := facePoly S (fun j => (T.v j).2)
  have pair : ∀ j, (p.coeff j,q.coeff j) = if j ∈ S then T.v j else 0 := by
    intro j
    simp only [p,q,faceCoeff]
    split <;> rfl
  have supp : ∀ j, (p.coeff j ≠ 0 ∨ q.coeff j ≠ 0) ↔ j ∈ S := by
    intro j
    have eq := pair j
    by_cases hs : j ∈ S
    · rw [ite_eq_left hs] at eq
      exact iff_of_true (by
        by_contra! hn
        exact T.live j (Finset.mem_filter.mp hs).1 (eq.symm.trans (Prod.ext hn.1 hn.2))) hs
    · rw [ite_eq_right hs] at eq
      exact iff_of_false (fun h => h.elim (fun hp => hp (congrArg Prod.fst eq))
        (fun hq => hq (congrArg Prod.snd eq))) hs
  have top : m ∈ S := Finset.mem_filter.mpr ⟨T.peak, by rw [T.pivot]⟩
  have vanish : ∀ j, m < j → p.coeff j = 0 ∧ q.coeff j = 0 := by
    intro j hj
    by_contra! hn
    obtain ⟨hj',he⟩ := Finset.mem_filter.mp ((supp j).mp (or_iff_not_imp_left.mpr fun h => hn (not_not.mp h)))
    have lt : (m:ℚ) < j := by exact_mod_cast hj
    linarith [T.above j hj' hj, mul_pos (sub_pos.mpr lt) (sub_pos.mpr rb)]
  have deg : max p.natDegree q.natDegree = m := by
    apply le_antisymm
    · exact max_le (natDegree_le_iff_coeff_eq_zero.mpr (fun j hj => (vanish j hj).1))
        (natDegree_le_iff_coeff_eq_zero.mpr (fun j hj => (vanish j hj).2))
    · by_contra! hlo
      obtain ⟨hp,hq⟩ := max_lt_iff.mp hlo
      exact ((supp m).mpr top).elim (fun h => h (coeff_eq_zero_of_natDegree_lt hp))
        (fun h => h (coeff_eq_zero_of_natDegree_lt hq))
  have lattice : ∀ j, p.coeff j ≠ 0 ∨ q.coeff j ≠ 0 → Grid e (((m:ℚ)-j)*b) := by
    intro j hj
    obtain ⟨mem,he⟩ := Finset.mem_filter.mp ((supp j).mp hj)
    obtain ⟨k,hk⟩ := T.grid j mem
    obtain ⟨l,hl'⟩ := T.grid m T.peak
    rw [T.pivot] at hl'
    have jm : j ≤ m := by
      by_contra! lt
      have hv := vanish j lt
      exact hj.elim (fun h => h hv.1) (fun h => h hv.2)
    have le : A ≤ T.ν j := by
      have lt : (j:ℚ) ≤ m := by exact_mod_cast jm
      linarith [mul_le_mul_of_nonneg_right lt (hr.trans rb.le)]
    have lk : l ≤ k := by
      have : (l:ℚ) ≤ k := by rw [← hl', ← hk]; exact mul_le_mul_of_nonneg_left le (by positivity)
      exact_mod_cast this
    refine ⟨k-l, ?_⟩
    rw [show ((m:ℚ)-j)*b = T.ν j - A by linarith, Nat.cast_sub lk, ← hk, ← hl', mul_sub]
  refine ⟨⟨b,hr.trans_lt rb,p,q,deg,lattice,i,him,
    (supp i).mpr (Finset.mem_filter.mpr ⟨hi',ib⟩)⟩,rb,?_,all,?_⟩
  · simpa using all 0 T.zero
  · intro j
    simpa only [S,Finset.mem_filter] using pair j

end Resolution
namespace Resolution

/-- Evaluate the integral Bézout identity at the current center.
    The coefficient ring can be a ring of convergent parameter germs.
    z is the uniformizer after ramifying by e. -/
theorem bezout_order {R : Type*} [CommRing R] [IsDomain R] {z : R}
    (hz : z ≠ 0) (hu : ¬ IsUnit z) {k N : ℕ} {p q u v : R}
    (hp : z^k ∣ p) (hq : z^k ∣ q) (h : u*p + v*q = z^N) : k ≤ N := by
  have hd : z^k ∣ z^N := by
    rw [← h]
    exact dvd_add (dvd_mul_of_dvd_right hp _) (dvd_mul_of_dvd_right hq _)
  by_contra! hn
  have h1 : z^(N+1) ∣ z^N := dvd_trans (pow_dvd_pow z hn) hd
  obtain ⟨w,hw⟩ := h1
  rw [pow_succ, mul_assoc] at hw
  have he : z*w = 1 := mul_left_cancel₀ (pow_ne_zero N hz) (by rw [mul_one]; exact hw.symm)
  exact hu (⟨⟨z,w,he,(mul_comm w z).trans he⟩,rfl⟩)

theorem bezout_cap {R : Type*} [CommRing R] [IsDomain R] {z : R}
    (hz : z ≠ 0) (hu : ¬ IsUnit z) {k e B : ℕ} {a : ℚ}
    (he : 0 < e) (ha : (e:ℚ)*a = k) {p q u v : R}
    (hp : z^k ∣ p) (hq : z^k ∣ q) (h : u*p + v*q = z^(e*B)) : a ≤ B := by
  apply le_of_mul_le_mul_left _ (show (0:ℚ) < e by exact_mod_cast he)
  rw [ha]
  exact_mod_cast bezout_order hz hu hp hq h

end Resolution
