import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/- Large rotations and the obstruction to a second supported split.
   p bounds the number of rows admitting a shear. -/
set_option autoImplicit false
noncomputable section
namespace KPShear

variable {p q v w z a n : ℤ}

def Narrow (p q v w z : ℤ) : Prop :=
  v-w ≤ q+3*p+2 ∧ v-w-3 < 2*q ∧ v-z ≤ q+2 ∧ z-w ≤ q+2 ∧ v-2 < q

theorem narrow (hp : 1 ≤ p) (big : 32*p ≤ q)
    (trace : v+w+z = 3) (square : v^2+w^2+z^2 = 6*a+5)
    (add : a-n ≤ v-2) (rot : q+3 ≤ v-w)
    (few : 6*(a+n) < (q+3*p+1)*(q+3*p+2)) : Narrow p q v w z := by
  have hz : 0 ≤ z*(z-1) := by
    rcases le_or_gt z 0 with h|h
    · exact mul_nonneg_of_nonpos_of_nonpos h (by omega)
    · exact mul_nonneg (by omega) (by omega)
  have eq := congrArg (fun x : ℤ => x^2) (show v+w = 3-z by omega)
  have ub : (v-w-2)*(v-w-1)+3*z*(z-1) ≤ 6*(a+n) := by linarith
  have gap : v-w ≤ q+3*p+2 := by
    by_contra! h
    have b : (q+3*p+1)*(q+3*p+2) ≤ (v-w-2)*(v-w-1) :=
      mul_le_mul (by omega) (by omega) (by omega) (by omega)
    linarith
  have low : (q+1)*(q+2) ≤ (v-w-2)*(v-w-1) :=
    mul_le_mul (by omega) (by omega) (by omega) (by omega)
  have mid : 9*z*(z-1) < 9*p*(2*q+3*p+3) := by linarith
  have wide : 9*p*(2*q+3*p+3) ≤ (q-3*p-1)*(q-3*p-4) := by
    nlinarith [mul_nonneg (show 0 ≤ q-32*p by omega) (show 0 ≤ q+8*p-5 by omega),
      mul_nonneg (show 0 ≤ p-1 by omega) (show 0 ≤ p by omega)]
  have left : 3*z ≤ q-3*p-1 := by
    by_contra! h
    have b : (q-3*p-1)*(q-3*p-4) ≤ (3*z)*(3*z-3) :=
      mul_le_mul (by omega) (by omega) (by omega) (by omega)
    linarith
  have right : -3*z ≤ q-3*p-1 := by
    by_contra! h
    have b : (q-3*p-1)*(q-3*p-4) ≤ (-3*z)*(-3*z+3) :=
      mul_le_mul (by omega) (by omega) (by omega) (by omega)
    linarith
  unfold Narrow
  omega

/-- j is a pivot in shifted coordinates and b a missing index.
    The two congruences along the chains are expressed with i and k. -/
theorem only_outer (h : Narrow p q v w z) (pos : 0 < q)
    {j b i k r : ℤ} (src : j ≤ z-3 ∨ j = v-3-3*i ∧ 0 ≤ i)
    (dst : z ≤ b ∨ b = w+3*k ∧ 0 ≤ k)
    (order : w ≤ z ∧ z ≤ v) (drop : j-b = r*q) (mult : 1 ≤ r) :
    r = 1 ∧ j = v-3-3*i ∧ b = w+3*k ∧ 0 ≤ i ∧ i < p := by
  unfold Narrow at h
  have le := mul_le_mul_of_nonneg_right mult pos.le
  by_cases he : r = 1
  · omega
  · have lt := mul_le_mul_of_nonneg_right (show 2 ≤ r by omega) pos.le
    omega

theorem large (hp : 1 ≤ p) (big : 32*p ≤ q)
    (trace : v+w+z = 3) (square : v^2+w^2+z^2 = 6*a+5)
    (add : a-n ≤ v-2) (rot : q+3 ≤ v-w)
    (exclude : ¬ Narrow p q v w z) :
    (q+3*p+1)*(q+3*p+2) ≤ 6*(a+n) :=
  le_of_not_gt (fun lt => exclude (narrow hp big trace square add rot lt))

theorem second_order (hp : 1 ≤ p) (big : 32*p ≤ q) {j : ℤ}
    (mass : 2*a = j*(j+1)) (add : a ≤ n+j) (rot : q+1 ≤ 2*j) :
    (q+3*p+1)*(q+3*p+2) ≤ 6*(a+n) := by
  have u : 4*(q+3*p+2) ≤ 9*j := by omega
  have m := mul_le_mul u u (by omega) (by omega)
  nlinarith [sq_nonneg j]

/-- If the normalized binomials shared a nonzero root then the
    shear coefficient c would be unchanged by the Vandermonde ratio. -/
theorem single_row {K : Type} [Field K] {c i b k : K}
    (diff : i ≠ b) (live : c ≠ 0) (eq : c*(i-k) = c*(b-k)) : False := by
  apply diff
  simpa using congrArg (fun t => t+k) (mul_left_cancel₀ live eq)

/-- For two pivots [1,2] over [2] with a half-turn, the normalized
    polynomials have the forms X²+c and X²-c. -/
theorem no_repeat {K : Type} [Field K] [CharZero K] {x c : K} (live : x ≠ 0)
    (a : x^2+c = 0) (b : x^2-c = 0) : False := by
  have h : 2*x^2 = 0 := by rw [show 2*x^2 = (x^2+c)+(x^2-c) by ring, a, b, add_zero]
  exact mul_ne_zero (by exact_mod_cast (show (2:ℕ) ≠ 0 by decide)) (pow_ne_zero _ live) h

/-- Integer budgets only. No realization by a polynomial flag is asserted. -/
def level : ℕ → ℤ
  | 0 => 10
  | k+1 => 3*level k+1

theorem profile_step (k : ℕ) :
    let j := level k
    let m := level (k+1)
    m*(m+1) = 9*j*(j+1)+2 ∧ m*(m-1) = 9*j*(j-1)+12*j := by
  change (3*level k+1)*(3*level k+1+1) = _ ∧ (3*level k+1)*(3*level k+1-1) = _
  constructor <;> ring

theorem profile_mass (k : ℕ) :
    10 ≤ level k ∧ (2*level k+1)^2 = 441*9^k ∧ 4*(level k)^2 < 441*9^k := by
  induction k with
  | zero => decide
  | succ k ih =>
    rw [level, pow_succ (9:ℤ)]
    refine ⟨by omega, ?_, ?_⟩ <;> nlinarith [ih.2.1, ih.1]

end KPShear
