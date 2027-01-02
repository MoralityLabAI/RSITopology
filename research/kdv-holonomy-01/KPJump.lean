import OrbitRate

/- One split on a rotating spatial chart. The data are first missing
   indices in the three chains, shifted by the size of the large flag. -/
set_option autoImplicit false
noncomputable section
open Resolution Physical OrbitDepth FixedGap
namespace KPJump

variable {a n q e f d B : ℕ} {s t root : State d B}

/-- v,w are extreme shifted gaps, z the remaining gap. Adding a
    pivot increases one gap by three and the length by one. -/
structure Cubic (a n q : ℕ) where
  v : ℤ
  w : ℤ
  z : ℤ
  trace : v+w+z = 3
  square : v^2+w^2+z^2 = 6*(a:ℤ)+5
  add : (a:ℤ)-n ≤ v-2
  rotation : (q:ℤ)+3 ≤ v-w

theorem cubic_bound (C : Cubic a n q) :
    (q+1)*(q+2) ≤ 6*(a+n) := by
  obtain ⟨v,w,z,tr,sq,add,rot⟩ := C
  have hz : 0 ≤ z*(z-1) := by
    rcases le_or_gt z 0 with h|h
    · exact mul_nonneg_of_nonpos_of_nonpos h (by omega)
    · exact mul_nonneg (by omega) (by omega)
  have sum := congrArg (fun x : ℤ => x^2) (show v+w = 3-z by omega)
  have bd : (v-w-2)*(v-w-1) ≤ 6*((a:ℤ)+n) := by
    linarith
  have h : ((q:ℤ)+1)*(q+2) ≤ 6*((a:ℤ)+n) :=
    le_trans (mul_le_mul (by omega) (by omega) (by omega) (by omega)) bd
  exact_mod_cast h

theorem quadratic_bound (j : ℕ) (jp : 1 ≤ j) (mass : 2*a = j*(j+1))
    (add : a ≤ n+j) (rot : q+1 ≤ 2*j) :
    (q+1)*(q+2) ≤ 6*(a+n) := by
  have le : (q+1)*(q+2) ≤ (2*j)*(2*j+1) :=
    Nat.mul_le_mul rot (by omega)
  have sq : j ≤ j*j := Nat.le_mul_of_pos_left _ jp
  nlinarith

/-- An actual split retaining at least two points per disk is either
    at the initial time scale or has a derivative-invariant chart. -/
inductive Split (d e f : ℕ) : Prop
| mk (q a n : ℕ) (factor : f = e*q) (load : e*(a+n) ≤ d+1)
    (retain : 2*q ≤ a+n)
    (chart : q ≤ 3 ∨ Nonempty (Cubic a n q) ∨
      ∃ j, 1 ≤ j ∧ 2*a = j*(j+1) ∧ a ≤ n+j ∧ q+1 ≤ 2*j)

theorem jump (h : Split d e f) (_ep : 0 < e) (inc : e < f) :
    ∃ q, 2 ≤ q ∧ f = e*q ∧ e*((q+1)*(q+2)) ≤ 6*(d+1) := by
  obtain ⟨q,a,n,factor,load,retain,chart⟩ := h
  have two : 2 ≤ q := by
    by_contra! lt
    have k := Nat.mul_le_mul_left e (show q ≤ 1 by omega)
    rw [Nat.mul_one] at k
    omega
  have bound : (q+1)*(q+2) ≤ 6*(a+n) := by
    rcases chart with low|c|⟨j,jp,mass,add,rot⟩
    · have : q = 2 ∨ q = 3 := by omega
      rcases this with rfl|rfl <;> omega
    · exact cubic_bound c.some
    · exact quadratic_bound j jp mass add rot
  refine ⟨q,two,factor,?_⟩
  calc
    _ ≤ e * (6*(a+n)) := Nat.mul_le_mul_left e bound
    _ = 6 * (e*(a+n)) := by ring
    _ ≤ _ := Nat.mul_le_mul_left 6 load

theorem step_square (h : Split d e f) (ep : 0 < e) (inc : e < f) :
    (f+e)*(f+2*e) ≤ 6*(d+1)*e := by
  obtain ⟨q,_,rfl,bound⟩ := jump h ep inc
  calc
    _ = e*((q+1)*(q+2))*e := by ring
    _ ≤ _ := Nat.mul_le_mul_right e bound

/-- At most k paid ramification jumps before reaching e. -/
inductive Chain (d : ℕ) : ℕ → ℕ → Prop
| base : Chain d 0 1
| step {k e f : ℕ} (pre : Chain d k e) (inc : e < f)
    (chart : Split d e f) : Chain d (k+1) f

theorem positive {k : ℕ} (h : Chain d k e) : 0 < e := by
  induction h with
  | base => decide
  | step _ inc _ ih => omega

theorem hierarchy {k : ℕ} (h : Chain d k e) :
    e^(2^k) ≤ (6*(d+1))^(2^k-1) := by
  induction h with
  | base => simp
  | @step k e f pre inc chart ih =>
    have mid : f^2 ≤ 6*(d+1)*e :=
      le_trans (by rw [sq]; exact Nat.mul_le_mul (by omega) (by omega))
        (step_square chart (positive pre) inc)
    rw [pow_succ, Nat.mul_comm (2^k) 2, pow_mul]
    have pos : 0 < 2^k := by positivity
    calc
      _ ≤ (6*(d+1)*e)^(2^k) := Nat.pow_le_pow_left mid _
      _ = (6*(d+1))^(2^k)*e^(2^k) := mul_pow _ _ _
      _ ≤ (6*(d+1))^(2^k)*(6*(d+1))^(2^k-1) :=
        Nat.mul_le_mul_left _ ih
      _ = _ := by rw [← pow_add]; congr 1; omega

end KPJump
