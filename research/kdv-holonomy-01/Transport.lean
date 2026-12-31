import Mathlib.Analysis.CStarAlgebra.Matrix
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.Tactic.Linarith

/- Finite matrix lemmas for KDV-HOLONOMY-01. Products act on the left. -/
set_option autoImplicit false
noncomputable section
open scoped Matrix Matrix.Norms.L2Operator

namespace Singularity
variable {n : Type} [Fintype n] [DecidableEq n]
local notation "Mat" => Matrix n n ℂ

def chain (A : ℕ → Mat) : ℕ → Mat
  | 0 => 1
  | k+1 => A k * chain A k

omit [DecidableEq n] in
theorem overlap {m : Type} [Fintype m] (U V : Matrix m n ℂ) (G F : Mat) :
    (V * F)ᴴ * (U * G) = Fᴴ * (Vᴴ * U) * G := by
  rw [Matrix.conjTranspose_mul]
  simp only [Matrix.mul_assoc]

theorem overlapError {m : Type} [Fintype m] [DecidableEq m]
    (U V W Z : Matrix m n ℂ) (hv : ‖V‖ ≤ 1) (hw : ‖W‖ ≤ 1) :
    ‖Vᴴ * U - Zᴴ * W‖ ≤ ‖U-W‖ + ‖V-Z‖ := by
  have a : ‖Vᴴ * (U-W)‖ ≤ ‖U-W‖ := by
    apply (Matrix.l2_opNorm_mul _ _).trans
    rw [Matrix.l2_opNorm_conjTranspose]
    exact mul_le_of_le_one_left (norm_nonneg _) hv
  have b : ‖(V-Z)ᴴ * W‖ ≤ ‖V-Z‖ := by
    apply (Matrix.l2_opNorm_mul _ _).trans
    rw [Matrix.l2_opNorm_conjTranspose]
    exact mul_le_of_le_one_right (norm_nonneg _) hw
  have d := (norm_add_le _ _).trans (add_le_add a b)
  rw [Matrix.mul_sub, Matrix.conjTranspose_sub, Matrix.sub_mul, sub_add_sub_cancel] at d
  exact d

theorem gauge (A G : ℕ → Mat) (h : ∀ i, G i * (G i)ᴴ = 1)
    (h0 : (G 0)ᴴ * G 0 = 1) (k : ℕ) :
    chain (fun i => (G (i+1))ᴴ * A i * G i) k = (G k)ᴴ * chain A k * G 0 := by
  induction k with
  | zero => simp [chain,h0]
  | succ j ih =>
    rw [chain, chain, ih]
    simp only [Matrix.mul_assoc]
    rw [← Matrix.mul_assoc (G j) (G j)ᴴ, h j, Matrix.one_mul]

theorem closedTrace (A G : ℕ → Mat) (h : ∀ i, G i * (G i)ᴴ = 1)
    (h0 : (G 0)ᴴ * G 0 = 1) (k : ℕ) (close : G k = G 0) :
    (chain (fun i => (G (i+1))ᴴ * A i * G i) k).trace = (chain A k).trace := by
  rw [gauge A G h h0, close, Matrix.trace_mul_cycle, h, Matrix.one_mul]

theorem retrace (A : ℕ → Mat) (h : ∀ i, (A i)ᴴ * A i = 1) (k : ℕ) :
    (chain A k)ᴴ * chain A k = 1 := by
  induction k with
  | zero => simp [chain]
  | succ j ih =>
    rw [chain, Matrix.conjTranspose_mul, Matrix.mul_assoc,
        ← Matrix.mul_assoc (A j)ᴴ (A j), h, Matrix.one_mul, ih]

/-- Minimum gain on all matrix inputs. Includes one-column tests by zero padding. -/
def Gain (A : Mat) (s : ℝ) : Prop := ∀ X : Mat, s * ‖X‖ ≤ ‖A * X‖

theorem gainPerturb {A B : Mat} {s e : ℝ} (ha : Gain A s) (he : ‖A-B‖ ≤ e) :
    Gain B (s-e) := by
  intro X
  have d := norm_sub_norm_le (A*X) (B*X)
  rw [← sub_mul] at d
  have b := (norm_mul_le (A-B) X).trans (mul_le_mul_of_nonneg_right he (norm_nonneg X))
  rw [sub_mul]
  linarith [ha X]

theorem noKernel {A B : Mat} {s e : ℝ} (ha : Gain A s) (he : ‖A-B‖ ≤ e)
    (gap : e < s) {X : Mat} (hx : B * X = 0) : X = 0 := by
  by_contra hn
  have h := gainPerturb ha he X
  rw [hx, norm_zero] at h
  exact (not_lt_of_ge h) (mul_pos (sub_pos.mpr gap) (norm_pos_iff.mpr hn))

variable [Nonempty n]

theorem contracted (A : ℕ → Mat) (ha : ∀ i, ‖A i‖ ≤ 1) (k : ℕ) :
    ‖chain A k‖ ≤ 1 := by
  induction k with
  | zero => simp [chain]
  | succ j ih =>
    rw [chain]
    exact (norm_mul_le _ _).trans ((mul_le_mul (ha j) ih (norm_nonneg _) zero_le_one).trans
      (by simp))

theorem accumulated (A B : ℕ → Mat) (ha : ∀ i, ‖A i‖ ≤ 1)
    (hb : ∀ i, ‖B i‖ ≤ 1) (e : ℝ) (he : ∀ i, ‖A i - B i‖ ≤ e) (k : ℕ) :
    ‖chain A k - chain B k‖ ≤ (k : ℝ)*e := by
  induction k with
  | zero => simp [chain]
  | succ j ih =>
    have p : ‖(A j - B j)*chain A j‖ ≤ e := by
      apply (norm_mul_le _ _).trans
      exact (mul_le_of_le_one_right (norm_nonneg _) (contracted A ha j)).trans (he j)
    have q : ‖B j*(chain A j - chain B j)‖ ≤ (j : ℝ)*e := by
      apply (norm_mul_le _ _).trans
      exact (mul_le_of_le_one_left (norm_nonneg _) (hb j)).trans ih
    have d := (norm_add_le _ _).trans (add_le_add p q)
    rw [sub_mul, mul_sub, sub_add_sub_cancel] at d
    rw [chain, chain, Nat.cast_succ, add_mul, one_mul, add_comm]
    exact d

#print axioms overlap
#print axioms overlapError
#print axioms gauge
#print axioms closedTrace
#print axioms retrace
#print axioms gainPerturb
#print axioms noKernel
#print axioms contracted
#print axioms accumulated
end Singularity
