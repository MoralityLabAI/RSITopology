import KPShear
import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.FinCases

/- Regular large rotations. The hypotheses encode the local Wronskian
   calculation, including the two reduced discriminants. -/
set_option autoImplicit false
noncomputable section
namespace KPThreshold

def cubic {R : Type} [CommRing R] (q z : R) : R :=
  -q^4 + q^2*(4*z^4-16*z^3+6*z^2+36*z+18) -
   117*z^4+468*z^3-378*z^2-324*z-81

theorem mod_three (q z : ZMod 3) (h : q ≠ 0) : cubic q z ≠ 0 := by
  fin_cases q <;> fin_cases z <;> first | exact (h rfl).elim | decide

theorem cubic_ne (q z : ℤ) (h : ¬ 3 ∣ q) :
    cubic q z * cubic q (-z) ≠ 0 := by
  have hn : (q : ZMod 3) ≠ 0 := by
    intro eq
    apply h
    exact (ZMod.intCast_zmod_eq_zero_iff_dvd q 3).mp eq
  have pos (u : ℤ) : cubic q u ≠ 0 := by
    intro eq
    have bad := congrArg (fun x : ℤ => (x : ZMod 3)) eq
    apply mod_three q u hn
    unfold cubic at *
    push_cast at bad
    exact bad
  exact mul_ne_zero (pos _) (pos _)

def quad (q b : ℤ) : ℤ :=
  (2*b-q-6)^2*(q^2-9)-36*(q+3-b)*(b-3)

theorem quadratic_test (q b : ℤ) (hq : 0 < q) :
    quad q b = 0 ↔ 2*b = q+3 ∨ 2*b = q+9 := by
  have eq : quad q b = q^2*((2*b-q-3)*(2*b-q-9)) := by unfold quad; ring
  rw [eq, mul_eq_zero, or_iff_right (pow_ne_zero 2 hq.ne'), mul_eq_zero]
  omega

/-- More than one point of this sign requires a vanishing discriminant.
    m is the number of sheared rows for this sign. -/
def Local (q m b c : ℤ) : Prop :=
  c ≤ m ∧ m ≤ 3 ∧
  (1 < c → (m = 2 ∧ quad q b = 0) ∨
    (m = 3 ∧ ∃ z : ℤ, cubic q z * cubic q (-z) = 0))

theorem multiplicity {q m b c : ℤ} (hq : 0 < q) (div : ¬ 3 ∣ q)
    (h : Local q m b c) (high : 1 < c) :
    c = 2 ∧ m = 2 ∧ ¬ 2 ∣ q := by
  rcases h.2.2 high with ⟨hm,hd⟩ | ⟨_,z,hd⟩
  · have t := (quadratic_test q b hq).mp hd
    have := h.1
    omega
  · exact (cubic_ne _ z div hd).elim

/-- At a nonzero point, two simple zeros of the two flag
    Wronskians cannot coincide. A further supported split costs four. -/
def Retained (q s : ℤ) : Prop :=
  ∃ m b c m' b' c' : ℤ, Local q m b c ∧ Local q m' b' c' ∧
    (1 < c ∨ 1 < c') ∧ 2*s ≤ c+c' ∧ (s ≥ 2 → c ≤ 1 ∨ c' ≤ 1)

theorem obstruction {q s : ℤ} (hq : 0 < q) (div : ¬ 3 ∣ q)
    (h : Retained q s) : s ≤ 1 ∧ ¬ 2 ∣ q := by
  obtain ⟨m,b,c,m',b',c',left,right,pair,mass,child⟩ := h
  have l := multiplicity hq div left
  have r := multiplicity hq div right
  by_cases k : 2 ≤ s
  · specialize child k
    rcases child with a|a
    · have := r (by omega)
      omega
    · have := l (by omega)
      omega
  · refine ⟨by omega, ?_⟩
    exact pair.elim (fun h => (l h).2.2) (fun h => (r h).2.2)

theorem strengthened {q s a n v w z : ℤ} (big : 96 ≤ q) (div : ¬ 3 ∣ q)
    (trace : v+w+z = 3) (square : v^2+w^2+z^2 = 6*a+5)
    (add : a-n ≤ v-2) (rot : q+3 ≤ v-w)
    (chart : KPShear.Narrow 3 q v w z → Retained q s) (extra : 2 ∣ q ∨ 2 ≤ s) :
    (q+10)*(q+11) ≤ 6*(a+n) := by
  have ex : ¬ KPShear.Narrow 3 q v w z := by
    intro narrow
    have := obstruction (by omega) div (chart narrow)
    omega
  have b := KPShear.large (by decide) big trace square add rot ex
  simpa only [show (3:ℤ)*3 = 9 by decide, show q+9+1 = q+10 by omega,
    show q+9+2 = q+11 by omega] using b

/-- Arithmetic at the two extremal ranks l=n+2. -/
theorem threshold (n : ℕ) :
    let l := n+2
    6*(2*(l*(3*l-1))-(3*l-2)-1) = (6*n+5+4)*(6*n+5+5) ∧
    6*(2*(l*(3*l+1))-(3*l-1)-1) = (6*n+7+4)*(6*n+7+5) := by
  dsimp
  rw [show 3*(n+2)-1 = 3*n+5 by omega, show 3*(n+2)-2 = 3*n+4 by omega]
  constructor
  · rw [show 2*((n+2)*(3*n+5)) = 6*n^2+19*n+16+3*n+4 by ring,
        show 6*n^2+19*n+16+3*n+4-(3*n+4)-1 = 6*n^2+19*n+15 by omega]
    ring
  · rw [show 2*((n+2)*(3*(n+2)+1)) = 6*n^2+23*n+23+3*n+5 by ring,
        show 6*n^2+23*n+23+3*n+5-(3*n+5)-1 = 6*n^2+23*n+22 by omega]
    ring

theorem optimal {d g q : ℕ} (bound : (g+4)*(g+5) ≤ 6*(d+1))
    (attain : 6*(d+1) = (q+4)*(q+5)) : g ≤ q := by
  by_contra! h
  have lo := Nat.mul_le_mul (show q+5 ≤ g+4 by omega) (show q+6 ≤ g+5 by omega)
  nlinarith

/-- Second family. The eta term has step r-1. The integral class
    comes from the coefficient just below the highest one of B. -/
theorem weights (n : ℕ) :
    let r := 6*n+7
    let j := 2*n+3
    let M := 3*n+5
    3*j = r+2 ∧ (n+3)*r = j*M+(r-1) ∧
    1+3*(j-1) = r ∧ j+2*(j-1) = r := by
  dsimp
  exact ⟨by omega, by ring, by omega, by omega⟩

theorem live (n i : ℕ) (pos : 0 < i) (lt : i < 6*n+7) :
    let r := 6*n+7
    let j := 2*n+3
    let M := 3*n+5
    ∃ a : ℕ, 0 < a ∧ (j+a*(r-1)) % r = i ∧ ¬ r ∣ 1+a*(r-M) := by
  let j := 2*n+3
  let r := 6*n+7
  let a := j+r-i
  have ap : 0 < a := by unfold a; omega
  have ar : a*r = r*(a-1)+r := by
    rw [Nat.mul_sub, Nat.mul_one, Nat.mul_comm a]
    have := Nat.le_mul_of_pos_right r ap
    omega
  have eq : j+a*(r-1) = i+r*(a-1) := by
    rw [Nat.mul_sub, Nat.mul_one]
    have h : a ≤ a*r := Nat.le_mul_of_pos_right _ (by unfold r; omega)
    unfold a r j at *
    omega
  have id : j*(r-(3*n+5)) = r-1+r*n := by
    unfold j r
    rw [show 6*n+7-(3*n+5) = 3*n+2 by omega, show 6*n+7-1 = 6*n+6 by omega]
    ring
  refine ⟨a,ap,?_,?_⟩
  · change (j+a*(r-1)) % r = i
    rw [eq, Nat.add_mul_mod_self_left, Nat.mod_eq_of_lt lt]
  · intro bad
    have h : r ∣ j*(1+a*(r-(3*n+5))) := dvd_mul_of_dvd_right bad _
    rw [show j*(1+a*(r-(3*n+5))) = j+a*(j*(r-(3*n+5))) by ring,
      id, mul_add, ← add_assoc, eq] at h
    have one := (Nat.dvd_add_iff_left (show r ∣ a*(r*n) from
      dvd_mul_of_dvd_right (dvd_mul_right _ _) _)).mpr h
    have two := (Nat.dvd_add_iff_left (dvd_mul_right r (a-1))).mpr one
    exact (Nat.not_le.mpr lt) (Nat.le_of_dvd pos two)

end KPThreshold
