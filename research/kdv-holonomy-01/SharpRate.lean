import RateFan

/- An exact comparison with all field-dependent additive constants.
   The input is a finite list of residue windows for each certificate.
   Analytic lifting and the certificate generator are separate. -/
set_option autoImplicit false
noncomputable section
open Finset RateFan
namespace SharpRate

structure Profile (d : ℕ) where
  B : ℕ
  pos : 0 < B
  width : Fin d → ℚ
  cap : ∀ i, width i ≤ B

variable {d : ℕ} {F : Type}

def score (p : Profile d) : ℝ := (volume p.width:ℝ)/p.B

theorem bounded (p : Profile d) : score p ≤ d := by
  have h : volume p.width ≤ (d:ℚ)*p.B := by
    calc
      _ ≤ ∑ _i : Fin d, (p.B:ℚ) :=
        sum_le_sum fun i _ => max_le (by positivity) (p.cap i)
      _ = _ := by simp
  unfold score
  apply (div_le_iff₀ (by exact_mod_cast p.pos : (0:ℝ) < p.B)).mpr
  exact_mod_cast h

/-- The lists hold the occupied integer offsets, not the gaps. Missing
    residues have empty lists. Zero displacements cost at most d edges
    including the last edge. -/
def Covers (p : Profile d) (B H : ℕ) : Prop :=
  p.B ≤ B ∧ ∃ S : Fin d → Finset ℕ,
    (∀ i, ∀ j ∈ S i, (j:ℚ) < p.width i) ∧ H ≤ d+∑ i, (S i).card

theorem covered {p : Profile d} {B H : ℕ} (hc : Covers p B H)
    {R : ℝ} (hr : 0 ≤ R) (ht : score p ≤ R) :
    (H:ℝ) ≤ R*B+2*d := by
  obtain ⟨le,S,hs,c⟩ := hc
  have a := support p.width S hs
  rw [Fintype.card_fin] at a
  have c' : (H:ℚ) ≤ d+∑ i, ((S i).card:ℚ) := by exact_mod_cast c
  have cv : (H:ℚ) ≤ volume p.width + 2*d := by linarith
  have u : (volume p.width:ℝ) ≤ R*p.B :=
    (div_le_iff₀ (by exact_mod_cast p.pos : (0:ℝ) < p.B)).mp ht
  have v : (H:ℝ) ≤ (volume p.width:ℝ) + 2*d := by exact_mod_cast cv
  linarith [mul_le_mul_of_nonneg_left (by exact_mod_cast le : (p.B:ℝ) ≤ B) hr]

def ticks (p : Profile d) (m : ℕ) : ℕ :=
  ∑ i, (range ⌈m*p.width i⌉₊).card

theorem dilation (p : Profile d) (m : ℕ) :
    (m:ℝ)*(volume p.width:ℝ) ≤ ticks p m := by
  have h : (m:ℚ)*volume p.width ≤ (ticks p m:ℚ) := by
    unfold volume ticks
    rw [mul_sum,Nat.cast_sum]
    apply sum_le_sum
    intro i _
    exact le_trans (by rw [mul_max_of_nonneg _ _ (by positivity : (0:ℚ) ≤ m),mul_zero])
      (dense ((m:ℚ)*p.width i))
  exact_mod_cast h

/-- Realize arbitrarily large dilations in ONE field. The field is
    chosen before the threshold and may depend on the finite profile. -/
def Realize (p : Profile d) (runs : F → ℕ → ℕ → Prop) : Prop :=
  ∃ f, ∀ K : ℕ, ∃ m B H : ℕ, K < m ∧ runs f B H ∧ B ≤ m*p.B ∧ ticks p m ≤ H

def Fits (runs : F → ℕ → ℕ → Prop) (R : ℝ) : Prop :=
  ∀ f, ∃ C : ℝ, ∀ B H, runs f B H → (H:ℝ) ≤ R*B+C

theorem obstruction {p : Profile d} {runs : F → ℕ → ℕ → Prop}
    (realize : Realize p runs) {R : ℝ} (hr : 0 ≤ R) (low : R < score p) :
    ¬ Fits runs R := by
  rintro fit
  obtain ⟨f,hf⟩ := realize
  obtain ⟨C,hC⟩ := fit f
  have pos := sub_pos.mpr ((lt_div_iff₀ (by exact_mod_cast p.pos : (0:ℝ) < p.B)).mp low)
  obtain ⟨K,hK⟩ := exists_nat_gt (C/((volume p.width:ℝ)-R*p.B))
  obtain ⟨m,B,H,hm,run,le,hi⟩ := hf K
  have big := (div_lt_iff₀ pos).mp (hK.trans (by exact_mod_cast hm : (K:ℝ) < m))
  have bd : (B:ℝ) ≤ m*(p.B:ℝ) := by exact_mod_cast le
  have hi' : (ticks p m:ℝ) ≤ H := by exact_mod_cast hi
  linarith [hC B H run, dilation p m,mul_le_mul_of_nonneg_left bd hr]

def values (stages : ℕ → Set (Profile d)) : Set ℝ :=
  insert 0 {v | ∃ n p, p ∈ stages n ∧ score p = v}

theorem exact_rate {stages : ℕ → Set (Profile d)} {runs : F → ℕ → ℕ → Prop}
    (cover : ∀ f B H, runs f B H → ∃ n p, p ∈ stages n ∧ Covers p B H)
    (lift : ∀ n p, p ∈ stages n → Realize p runs) (R : ℝ) (hr : 0 ≤ R) :
    Fits runs R ↔ sSup (values stages) ≤ R := by
  have zero : (0:ℝ) ∈ values stages := Set.mem_insert _ _
  have bdd : BddAbove (values stages) := by
    refine ⟨d,?_⟩
    rintro v (rfl|⟨n,p,_,rfl⟩)
    · positivity
    · exact bounded p
  constructor
  · intro fit
    apply csSup_le ⟨0,zero⟩
    rintro v (rfl|⟨n,p,hp,rfl⟩)
    · exact hr
    · exact le_of_not_gt fun h => obstruction (lift n p hp) hr h fit
  · intro bound f
    refine ⟨2*d,?_⟩
    intro B H run
    obtain ⟨n,p,hp,hc⟩ := cover f B H run
    exact covered hc hr ((le_csSup bdd (show score p ∈ values stages from
      Or.inr ⟨n,p,hp,rfl⟩)).trans bound)

theorem triple {H B b g c : ℚ} (hb : 0 ≤ b) (h : H ≤ 6*g-b+c)
    (pay : 4*g+3*b ≤ B) :
    H ≤ 3*B/2+c ∧ (2*g ≤ 3*b → H ≤ B+c) := by
  constructor
  · linarith
  · intro hg
    linarith

theorem triple_lower {R : ℝ} (h : R < 3/2) :
    ∃ q : ℕ, 3 ≤ q ∧ R*(2*q+4) < 3*q-1/2 := by
  have hp : 0 < 3-2*R := by linarith
  obtain ⟨k,hk⟩ := exists_nat_gt ((4*R+1/2)/(3-2*R))
  refine ⟨k+3,by omega,?_⟩
  push_cast
  linarith [(div_lt_iff₀ hp).mp hk]

/-- One near-maximal path bounds the error of a bounded-degree stage
    even when it is charged a fixed additive loss. -/
theorem finite_error {a R H B loss J : ℚ}
    (positive : 0 < B) (jp : 0 < J)
    (upper : H ≤ a*B+2*(d:ℚ)) (lower : R*B ≤ H+loss)
    (long : (loss+2*(d:ℚ))*J^2 < B) : R < a+1/J^2 := by
  have le : (R-a)*B ≤ loss+2*(d:ℚ) := by linarith
  have h := (mul_le_mul_of_nonneg_right le (sq_nonneg J)).trans_lt long
  have k : (R-a)*J^2 < 1 := (mul_lt_mul_iff_left₀ positive).mp (by
    linarith only [h])
  linarith [(lt_div_iff₀ (by positivity : 0 < J^2)).mpr k]

/-- Distinct rational candidates with bounded denominators are separated. -/
theorem separation {u v m n J : ℕ} (mp : 0 < m) (np : 0 < n)
    (mj : m ≤ J) (nj : n ≤ J) (lt : (u:ℚ)/m < v/n) :
    (u:ℚ)/m+1/(J:ℚ)^2 ≤ v/n := by
  have eq := (div_lt_div_iff₀ (by positivity : (0:ℚ)<m) (by positivity : (0:ℚ)<n)).mp lt
  have gap : u*n+1 ≤ v*m := Nat.succ_le_of_lt (by exact_mod_cast eq)
  have mul : m*n ≤ J^2 := by simpa [sq] using Nat.mul_le_mul mj nj
  have ij : 1/(J:ℚ)^2 ≤ 1/((m:ℚ)*n) :=
    one_div_le_one_div_of_le (by positivity) (by exact_mod_cast mul)
  apply le_trans (add_le_add le_rfl ij)
  have g : (u:ℚ)*n+1 ≤ v*m := by exact_mod_cast gap
  field_simp
  linarith

end SharpRate
