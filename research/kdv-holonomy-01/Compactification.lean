import Certification

/- The fixed sphere, including the outgoing direction at infinity.
   Input is primitive in the parameter. An evaluated Bezout identity
   controls each translated constant coefficient. -/
set_option autoImplicit false
noncomputable section
open Polynomial Filter Topology
namespace Resolution

namespace Series
variable (G : Series)

/-- Coefficient of z^(e*B) in the evaluated integral Bezout identity
    after t=z^e. The two coefficient arrays in the sum are cofactors. -/
def Evaluated (B : ℕ) : Prop :=
  ∀ Q, G.Translate Q → ∃ e : ℕ, 0 < e ∧ ∃ u v : ℕ → ℂ,
    (∑ j ∈ Finset.range (e*B+1),
      ((Q.c 0 (j/(e:ℚ))).1 * u (e*B-j) + (Q.c 0 (j/(e:ℚ))).2 * v (e*B-j))) = 1

theorem of_evaluated {B : ℕ} (h : G.Evaluated B) : G.Cap B := by
  intro Q ht
  obtain ⟨e,he,u,v,hu⟩ := h Q ht
  by_contra! hn
  apply zero_ne_one (α:=ℂ)
  rw [← hu]
  symm
  apply Finset.sum_eq_zero
  intro j hj
  have hj' := Nat.le_of_lt_succ (Finset.mem_range.mp hj)
  have hle : (j:ℚ)/e ≤ B := by
    apply (div_le_iff₀ (by positivity : (0:ℚ) < e)).mpr
    rw [mul_comm]
    exact_mod_cast hj'
  simp [hn _ hle]

def reverse (G : Series) : Series where
  D := G.D
  c j u := if j ≤ G.D then G.c (G.D-j) u else 0
  bound j _ hj := ite_eq_right (by omega)

theorem rev_grid (h : G.Integral 1) : G.reverse.Integral 1 := by
  intro j u hu
  by_cases le : j ≤ G.D
  · exact h (G.D-j) u (by simpa [reverse,le] using hu)
  · simp [reverse,le] at hu

theorem nonnegative (h : G.Integral 1) : ∀ w < 0, G.slice 0 w = 0 := by
  rw [below_empty]
  intro j v hv
  obtain ⟨k,hk⟩ := h j v hv
  simp only [Nat.cast_one,one_mul] at hk
  rw [hk,mul_zero,add_zero]
  positivity

theorem root_coeff (j : ℕ) : coeffs (G.slice 0 0) j = G.c j 0 := by
  rw [slice_coeff]; simp

theorem root_degree {p : Pair} (he : G.slice 0 0 = p) : dimension p ≤ G.D := by
  have vanish : ∀ j, G.D < j → coeffs p j = 0 := by
    intro j hj
    rw [← he,root_coeff,G.bound _ _ hj]
  exact max_le
    (natDegree_le_iff_coeff_eq_zero.mpr fun j hj => congrArg Prod.fst (vanish j hj))
    (natDegree_le_iff_coeff_eq_zero.mpr fun j hj => congrArg Prod.snd (vanish j hj))

theorem infinity_pivot {p : Pair} (hg : G.Integral 1)
    (he : G.slice 0 0 = p) (hp : p ≠ 0) : G.reverse.Pivot (G.D - dimension p) 0 0 := by
  have nd := G.root_degree he
  have top : coeffs p (dimension p) ≠ 0 := by
    intro hz
    by_cases h1 : p.1 = 0
    · have ne : p.2 ≠ 0 := fun h2 => hp (Prod.ext h1 h2)
      have eq : dimension p = p.2.natDegree := by simp [dimension,h1]
      rw [eq] at hz
      exact (leadingCoeff_ne_zero.mpr ne) (congrArg Prod.snd hz)
    by_cases h2 : p.2 = 0
    · have eq : dimension p = p.1.natDegree := by simp [dimension,h2]
      rw [eq] at hz
      exact (leadingCoeff_ne_zero.mpr h1) (congrArg Prod.fst hz)
    rcases max_choice p.1.natDegree p.2.natDegree with l|r
    · rw [show dimension p = _ from l] at hz
      exact (leadingCoeff_ne_zero.mpr h1) (congrArg Prod.fst hz)
    · rw [show dimension p = _ from r] at hz
      exact (leadingCoeff_ne_zero.mpr h2) (congrArg Prod.snd hz)
  constructor
  · simpa using G.reverse.nonnegative (G.rev_grid hg)
  · have le := Nat.sub_le G.D (dimension p)
    rw [mul_zero,add_zero,root_coeff]
    simp only [reverse,ite_eq_left le,Nat.sub_sub_self nd]
    rw [← G.root_coeff,he]
    exact top
  · intro j hj
    have le : j ≤ G.D := by omega
    have gt : dimension p < G.D-j := by omega
    obtain ⟨l,r⟩ := max_lt_iff.mp gt
    rw [mul_zero,add_zero,root_coeff]
    simp only [reverse,ite_eq_left le]
    rw [← G.root_coeff,he]
    exact Prod.ext (coeff_eq_zero_of_natDegree_lt l) (coeff_eq_zero_of_natDegree_lt r)
end Series
end Resolution

namespace Resolution
open Series

/-- A primitive homogeneous presentation on the sphere. At a regular
    initial point the branch has zero mass and needs no call to resolve. -/
structure Sphere (B : ℕ) where
  G : Series
  hg : G.Integral 1
  primitive : G.slice 0 0 ≠ 0
  finite : ∀ a ∈ holes (G.slice 0 0), (G.shift a 0).Evaluated B
  inf : dimension (G.slice 0 0) < G.D → G.reverse.Evaluated B

namespace Sphere
variable {B : ℕ} (S : Sphere B)

def p : Pair := S.G.slice 0 0
abbrev Index := {a : ℂ // a ∈ holes S.p}

theorem at_origin (a : ℂ) : (S.G.shift a 0).Pivot (weight S.p a) 0 0 := by
  have hf : S.G.Front 0 0 S.p := ⟨S.G.nonnegative S.hg,rfl,S.primitive⟩
  simpa using S.G.recenter hf a

def finiteState (a : S.Index) : State (weight S.p a) B :=
  State.startAt _ (S.G.shift_grid S.hg (dvd_refl _) (Or.inr ⟨0,by simp⟩))
    ((S.G.shift a 0).of_evaluated (S.finite _ a.property)) (weight_pos a.property)
    (S.at_origin a)

def infState (h : dimension S.p < S.G.D) : State (S.G.D - dimension S.p) B :=
  State.startAt _ (S.G.rev_grid S.hg) (S.G.reverse.of_evaluated (S.inf h))
    (Nat.sub_pos_of_lt h) (S.G.infinity_pivot S.hg rfl S.primitive)

def atInfinity : ℕ :=
  if h : dimension S.p < S.G.D then State.mass (S.infState h).resolve else 0

/-- Resolve all finite common roots and the one possible root at infinity. -/
theorem conserved :
    dimension (reduced S.p) + (∑ a : S.Index, State.mass (S.finiteState a).resolve)
      + S.atInfinity = S.G.D := by
  have each : ∀ a : S.Index, State.mass (S.finiteState a).resolve = weight S.p a :=
    fun a => State.complete _
  have extra : S.atInfinity = S.G.D - dimension S.p := by
    unfold atInfinity
    split
    · exact State.complete _
    · omega
  have eq : (∑ a : S.Index, weight S.p a) = ∑ a ∈ holes S.p, weight S.p a :=
    Finset.sum_attach (holes S.p) (weight S.p)
  simp_rw [each]
  rw [eq,budget (p := S.p) S.primitive,extra]
  exact Nat.add_sub_of_le (S.G.root_degree (p := S.p) rfl)

theorem depth {d : ℕ} (s : State d B) (hd : d ≤ S.G.D) :
    s.h+1 ≤ 1+S.G.D*(B-1) := by
  have hh := s.depth
  have hp := s.credit.2.1
  have hd0 : 0 < d := lt_of_lt_of_le (Nat.mul_pos s.credit.1 hp) s.credit.2.2.1
  cases B with
  | zero => simp at hh; omega
  | succ B =>
    rw [Nat.mul_succ] at hh
    have h := Nat.mul_le_mul_right B hd
    rw [Nat.succ_sub_one]
    omega
end Sphere
end Resolution

namespace Resolution.Sphere

variable {B : ℕ} {ι : Type} {l : Filter ι} (S : Sphere B)
variable (obs : ∀ d (s : State d B), State.Observation s l)

def omitted {d : ℕ} (s : State d B) (i : ι) :=
  (obs d s).outer i - State.captured (obs d) s.resolve i

theorem omitted_limit {d : ℕ} (s : State d B) :
    Tendsto (omitted obs s) l (𝓝 0) := by
  have h := (obs d s).outer_limit.sub (State.capture_limit (obs d) s)
  rw [sub_self] at h
  exact h

def allGaps (i : ι) :=
  (∑ a : S.Index, omitted obs (S.finiteState a) i) +
    if h : dimension S.p < S.G.D then omitted obs (S.infState h) i else 0

/-- Simultaneous limit over the compact sphere. The original component
    keeps the complement of the outermost disks. -/
theorem allGaps_limit : Tendsto (S.allGaps obs) l (𝓝 0) := by
  have h := tendsto_finsetSum (Finset.univ : Finset S.Index)
    (fun a _ => omitted_limit obs (S.finiteState a))
  simp only [Finset.sum_const_zero] at h
  unfold allGaps
  by_cases hp : dimension S.p < S.G.D
  · have g := h.add (omitted_limit obs (S.infState hp))
    simp only [dite_eq_left hp]
    rw [zero_add] at g
    exact g
  · simp only [dite_eq_right hp, add_zero]
    exact h

theorem no_escape (lost : ι → ℝ)
    (h : ∀ᶠ i in l, 0 ≤ lost i ∧ lost i ≤ S.allGaps obs i) :
    Tendsto lost l (𝓝 0) := by
  exact tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds (S.allGaps_limit obs)
    (h.mono fun _ h => h.1) (h.mono fun _ h => h.2)

end Resolution.Sphere
