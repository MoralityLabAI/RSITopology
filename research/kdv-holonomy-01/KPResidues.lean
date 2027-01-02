import RateFan

/- Arithmetic of the arbitrary-rank square family.  n = rank - 2.
   Nonzero exponent classes use the leading monomial in the extra
   parameter. The zero class uses the coefficient just below the top
   of the square of the first polynomial. -/
set_option autoImplicit false
noncomputable section
namespace KPResidues

def sheets (n : ℕ) := 6*n+5
def start (n : ℕ) := 2*n+2
def step (n : ℕ) := 3*n+2
def last (n : ℕ) := 3*n+4
def size (n : ℕ) := (n+2)*(3*n+5)

theorem weights (n : ℕ) :
    3*start n = sheets n+1 ∧ 2*step n+1 = sheets n ∧
    (n+2)*sheets n = start n*last n+step n ∧
    1+3*(2*start n-1) = 2*sheets n := by
  unfold sheets start step last
  refine ⟨by omega,by omega,by ring,by omega⟩

theorem congruence (n a : ℕ) :
    start n*(1+a*(sheets n-last n)) =
      start n+a*step n+sheets n*(a*n) := by
  have gap : sheets n-last n = 3*n+1 := by unfold sheets last; omega
  rw [gap]
  unfold start sheets step
  ring

theorem live (n i : ℕ) (pos : 0 < i) (lt : i < sheets n) :
    ∃ a : ℕ, 0 < a ∧ (start n+a*step n) % sheets n = i ∧
      ¬ sheets n ∣ 1+a*(sheets n-last n) := by
  have sp : 0 < start n := by unfold start; omega
  let b := start n+sheets n-i
  have bp : 0 < b := by unfold b; omega
  have be : b+i = start n+sheets n := by unfold b; omega
  have eq : start n+2*b*step n = i+sheets n*(b-1) := by
    have m := congrArg (fun z : ℕ => b*z) (weights n).2.1
    rw [Nat.mul_sub (sheets n) b 1,Nat.mul_one]
    have low : sheets n ≤ sheets n*b := Nat.le_mul_of_pos_right _ bp
    have prod : 2*b*step n+b = sheets n*b := by
      rw [Nat.mul_comm (sheets n) b,← m]
      ring
    omega
  refine ⟨2*b,by omega,?_,?_⟩
  · rw [eq,Nat.add_mul_mod_self_left,Nat.mod_eq_of_lt lt]
  · intro dv
    have h := dvd_mul_of_dvd_right dv (start n)
    rw [congruence,eq] at h
    have partialSum : sheets n ∣ i+sheets n*(b-1) :=
      (Nat.dvd_add_iff_left (dvd_mul_right _ (2*b*n))).mpr h
    have hi : sheets n ∣ i :=
      (Nat.dvd_add_iff_left (dvd_mul_right _ (b-1))).mpr partialSum
    exact (Nat.not_le.mpr lt) (Nat.le_of_dvd pos hi)

theorem trace_term (n : ℕ) :
    start n+(2*start n-1) = sheets n ∧
    1+3*(2*start n-1) = 2*sheets n := by
  unfold sheets start
  omega

/-- In each three consecutive degree choices there is at most one
    forbidden class. Decreasing the rank by one changes that class. -/
theorem admissible (n d : ℕ) (fit : 2*size (n+1) ≤ d) :
    ∃ m k : ℕ, n ≤ m ∧ m ≤ n+1 ∧ 1 ≤ k ∧
      d+1 = 2*size m+k ∧ ¬ 3 ∣ k ∧ sheets n ≤ sheets m := by
  have diff : 2*size (n+1) = 2*size n + 12*n+28 := by unfold size; ring
  by_cases h : 3 ∣ d+1-2*size (n+1)
  · refine ⟨n,d+1-2*size n,le_rfl,by omega,by omega,by omega,?_,le_rfl⟩
    omega
  · exact ⟨n+1,d+1-2*size (n+1),by omega,le_rfl,by omega,by omega,h,
      by unfold sheets; omega⟩

end KPResidues
