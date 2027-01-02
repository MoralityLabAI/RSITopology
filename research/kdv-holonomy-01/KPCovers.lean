import KPResidues
import KPJump

/- Two different growth regimes. The inputs assert the analytic
   estimates for actual trajectories, with the field quantified
   BEFORE the unbounded cover order. -/
set_option autoImplicit false
noncomputable section
open KPResidues
namespace KPCovers

variable {F : Type} {d r : ℕ}

theorem choose_rank (hd : 55 ≤ d) :
    ∃ l n : ℕ, 3 ≤ l ∧ 3*l+1 ≤ n ∧
      d = 4*(6*l-7)+n+(3*l-5)-3 ∧ d < 5*((6*l-7)+6) := by
  refine ⟨(d+35)/30,d+36-27*((d+35)/30),?_⟩
  omega

/-- Signed orders at the generic axis and at its specialization. -/
theorem count (l n : ℤ) (hl : 3 ≤ l) (hn : 3*l+1 ≤ n) :
    let A := 3*l-5
    let M := A+3
    let w := M+A
    2*M-(-2*A) = 2*w ∧
    2*M+n-1-(-3*A+2) = 2*w+n+A-3 ∧
    (2-A)+(2*w+n+A-3)-2*w = n-1 ∧
    2-A < 0 ∧ 0 < n-1 := by
  dsimp
  omega

def Fits (run : F → ℕ → ℕ → Prop) (R : ℝ) : Prop :=
  ∀ f, ∃ C : ℝ, ∀ B H, run f B H → (H:ℝ) ≤ R*B+C

def SequenceAt (run : F → ℕ → ℕ → Prop) (r : ℕ) : Prop :=
  ∃ C : ℝ, ∀ T : ℕ, ∃ K : ℕ, T < K ∧
    ∃ f, ∀ L : ℕ, ∃ m B H : ℕ, L < m ∧ run f B H ∧
      (B:ℝ) ≤ m*((K:ℝ)+C) ∧ m*((r:ℝ)*K-C) ≤ (H:ℝ)

theorem slope {run : F → ℕ → ℕ → Prop} {R : ℝ} (nonneg : 0 ≤ R)
    (fit : Fits run R) (seq : SequenceAt run r) : (r:ℝ) ≤ R := by
  by_contra! small
  have gap := sub_pos.mpr small
  obtain ⟨C,gen⟩ := seq
  obtain ⟨T,hT⟩ := exists_nat_gt ((R*C+C)/((r:ℝ)-R))
  obtain ⟨K,t,f,realize⟩ := gen T
  have hK := (div_lt_iff₀ gap).mp (hT.trans (by exact_mod_cast t : (T:ℝ)<K))
  have hp : 0 < (r:ℝ)*K-C-R*(K+C) := by linarith
  obtain ⟨D,bound⟩ := fit f
  obtain ⟨L,hL⟩ := exists_nat_gt (D/((r:ℝ)*K-C-R*(K+C)))
  obtain ⟨m,B,H,hm,ok,le,lo⟩ := realize L
  have big := (div_lt_iff₀ hp).mp (hL.trans (by exact_mod_cast hm : (L:ℝ)<m))
  linarith [bound B H ok,mul_le_mul_of_nonneg_left le nonneg]

theorem linear {run : F → ℕ → ℕ → Prop} {R : ℝ} (hd : 55 ≤ d) (nonneg : 0 ≤ R)
    (fit : Fits run R)
    (axis : ∀ l n : ℕ, 3 ≤ l → 3*l+1 ≤ n →
      d = 4*(6*l-7)+n+(3*l-5)-3 → SequenceAt run (6*l-7)) :
    (d:ℝ)/5-6 < R := by
  obtain ⟨l,n,hl,hn,eq,est⟩ := choose_rank hd
  have le := slope nonneg fit (axis l n hl hn eq)
  have h : (d:ℝ) < 5*((↑(6*l-7) : ℝ)+6) := by exact_mod_cast est
  linarith

theorem component_count (l : ℤ) (hl : 3 ≤ l) :
    let A := 3*l-5
    let M := A+3
    let w := M+A
    2*M-(-2*A) = 2*w ∧
    M-1-(-A-1) = w ∧
    A-1+w-2*w = -M-1 ∧
    0 < A-1 ∧ -M-1 < 0 ∧ 3*w = 18*(l-3)+33 := by
  dsimp
  omega

theorem subsequence {run : F → ℕ → ℕ → Prop} {R : ℝ} (k : ℕ)
    (nonneg : 0 ≤ R) (fit : Fits run R)
    (component : SequenceAt run (6*(k+3)-7)) :
    ((18*k+33:ℕ):ℝ)/3 ≤ R := by
  have eq : 18*k+33 = 3*(6*(k+3)-7) := by omega
  rw [eq, Nat.cast_mul, Nat.cast_ofNat]
  linarith [slope nonneg fit component]

/-- In the one-jump subclass the two bounds differ by an
    absolute constant for every sufficiently large d. -/
theorem regular_witness (hd : 48 ≤ d) :
    ∃ m k, 1 ≤ k ∧ d+1 = 2*size m+k ∧ ¬ 3 ∣ k ∧
      6*(d+1) ≤ (sheets m+19)^2 := by
  classical
  let P := fun n => 2*size (n+2) > d
  have ex : ∃ n, P n := by
    refine ⟨d,?_⟩
    unfold P size
    nlinarith
  let j := Nat.find ex
  have hi : d < 2*size (j+2) := Nat.find_spec ex
  have lo : 2*size (j+1) ≤ d := by
    by_cases h : j = 0
    · rw [h]; exact hd
    have step := Nat.find_min ex (show j-1 < j by omega)
    change ¬ (2*size (j-1+2) > d) at step
    rw [show j-1+2=j+1 by omega] at step
    omega
  obtain ⟨m,k,_,_,p,deg,avoid,ge⟩ := admissible j d lo
  refine ⟨m,k,p,deg,avoid,?_⟩
  have cap : 6*(2*size (j+2)) ≤ (sheets j+19)^2 := by
    unfold size sheets
    nlinarith
  exact (Nat.mul_le_mul_left 6 (show d+1 ≤ 2*size (j+2) by omega)).trans
    (cap.trans (Nat.pow_le_pow_left (Nat.add_le_add_right ge _) _))

end KPCovers
