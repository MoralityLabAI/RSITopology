import Physical
import Sharp

/- First-jet wave specializations. The ODE balance identities and the
   weighted profiles entering these results are derived in physical/README.md. -/
set_option autoImplicit false
noncomputable section
open Resolution Polynomial Physical Filter Topology
namespace Waves

theorem pole_balance (p k : ℂ) (hp : p ≠ 0)
    (flow : 48*p-48*p^2 = 0) (wave : -4*p*k = 4*p) :
    p = 1 ∧ k = -1 := by
  constructor
  · apply sub_eq_zero.mp
    apply mul_left_cancel₀ hp
    linear_combination -flow / 48
  · apply sub_eq_zero.mp
    apply mul_left_cancel₀ hp
    linear_combination -wave / 4

theorem critical_balance (E U U' a v v' : ℂ) (he : E ≠ 0) (hv : v ≠ 0)
    (eq : (6*U+4*a)*v' = (3*U'+4*E)*v) (hz : v' = 0) : U' ≠ 0 := by
  intro h
  rw [hz,h] at eq
  simp [he,hv] at eq

variable {d B : ℕ} (s : State d B)

/-- Read a child coefficient directly in the translated parent slices. -/
theorem align (a : s.Child) (j : ℕ) :
    coeffs (s.child a).p j =
      coeffs (move (s.G.slice s.edge.b
        (cost (s.child a)-j*((s.child a).edge.b-s.edge.b))) a) j := by
  let t := s.child a
  have he : t.G.slice t.edge.b (cost t) = t.p := t.front.2.1
  rw [← he,Series.slice_coeff]
  change coeffs (move (s.G.slice s.edge.b (cost t-j*t.edge.b+j*s.edge.b)) a) j = _
  rw [show cost t-j*t.edge.b+j*s.edge.b = cost t-j*(t.edge.b-s.edge.b) by ring]

/-- A gap of δ above the derivative face and a nonzero next value
    coordinate force an exact last zoom of relative exponent δ/m. -/
theorem last_zoom (a : s.Child) {δ : ℚ}
    (base : s.p.1 = 0)
    (gap : ∀ u, cost s < u → u < cost s+δ → s.G.slice s.edge.b u = 0)
    (live : (coeffs (move (s.G.slice s.edge.b (cost s+δ)) a) 0).1 ≠ 0) :
    ((s.child a).m:ℚ)*((s.child a).edge.b-s.edge.b) = δ ∧
    IsEmpty (s.child a).Child := by
  let t := s.child a
  have inc : 0 < t.edge.b-s.edge.b := sub_pos.mpr t.grow
  have bal : cost t = cost s+t.m*(t.edge.b-s.edge.b) := by
    change (s.A+((s.m:ℚ)-t.m)*s.edge.b)+t.m*t.edge.b =
      s.A+s.m*s.edge.b+t.m*(t.edge.b-s.edge.b)
    ring
  have upper : cost t ≤ cost s+δ := by
    apply cost_le
    change coeffs (move (s.G.slice s.edge.b (cost s+δ+↑(0:ℕ)*s.edge.b)) a) 0 ≠ 0
    rw [Nat.cast_zero,zero_mul,add_zero]
    exact fun h => live (congrArg Prod.fst h)
  have vanish : ∀ j, j < t.m → cost t - j*(t.edge.b-s.edge.b) < cost s+δ →
      coeffs t.p j = 0 := by
    intro j hj h
    have lo : cost s < cost t - j*(t.edge.b-s.edge.b) := by
      have j' : (j:ℚ) < t.m := by exact_mod_cast hj
      linarith [mul_lt_mul_of_pos_right j' inc]
    rw [align, gap _ lo h]
    simp [move,Resolution.coeffs]
  have eq : cost t = cost s+δ := by
    apply le_antisymm upper
    by_contra! h
    obtain ⟨j,hj,ne⟩ := t.edge.tie
    have zero := vanish j hj (by linarith [mul_nonneg (Nat.cast_nonneg (α:=ℚ) j) inc.le])
    exact ne.elim (fun l => l (congrArg Prod.fst zero)) (fun r => r (congrArg Prod.snd zero))
  refine ⟨by change (t.m:ℚ)*(t.edge.b-s.edge.b) = δ; linarith,?_⟩
  have const : t.p.1 = C (t.p.1.coeff 0) := by
    ext j
    cases j with
    | zero => simp
    | succ j =>
      rw [coeff_C,ite_eq_right (by omega : j+1 ≠ 0)]
      rcases lt_trichotomy (j+1) t.m with lt|me|gt
      · exact congrArg Prod.fst (vanish _ lt (by
          linarith [mul_pos (show 0 < (↑(j+1):ℚ) by positivity) inc]))
      · have first : (move (s.G.slice s.edge.b (cost s)) a).1 = 0 := by
          rw [cost,s.front.2.1]
          change taylor (a:ℂ) s.p.1 = 0
          rw [base,map_zero]
        have hj : cost t-↑(j+1)*(t.edge.b-s.edge.b) = cost s := by rw [me,bal]; ring
        change (coeffs t.p (j+1)).1 = 0
        rw [align,hj]
        simp [Resolution.coeffs, first]
      · apply coeff_eq_zero_of_natDegree_lt
        exact lt_of_le_of_lt ((le_max_left _ _).trans_eq t.edge.degree) gt
  have nz : t.p.1.coeff 0 ≠ 0 := by
    change (coeffs t.p 0).1 ≠ 0
    rw [align,Nat.cast_zero,zero_mul,sub_zero,eq]
    exact live
  refine ⟨fun c => ?_⟩
  have zero := (order_iff t.front.2.2 c (weight t.p c)).mp le_rfl 0 (weight_pos c.property)
  have hv := congrArg Prod.fst zero
  change (taylor (c:ℂ) t.p.1).coeff 0 = 0 at hv
  conv_lhs at hv => rw [const]
  simp at hv
  exact nz hv

end Waves
namespace CubicKP

/-- z=(1-h)x. Both coordinates include the unit (1-h)^3. -/
def pair (k : ℕ) (h z : ℂ) : ℂ × ℂ :=
  ((z-1)^2*(z+2)+h^(k+1)*(1-h)^3, -3*(1-h)*(z-1)*(z+1))

theorem specialize (k : ℕ) (h x a : ℂ) (ha : (1-h)*a = 1) :
    pair k h ((1-h)*x) = (1-h)^3 •
      (x^3-6*x*(a^2/2)+6*((2*a^3+h^(k+1))/6), -(3*x^2-3*a^2)) := by
  have a2 := congrArg (fun z : ℂ => z^2) ha
  have a3 := congrArg (fun z : ℂ => z^3) ha
  ext1
  · simp only [pair,Prod.smul_fst,smul_eq_mul]
    linear_combination 3*(1-h)*x*a2 - 2*a3
  · simp only [pair,Prod.smul_snd,smul_eq_mul]
    linear_combination -3*(1-h)*a2

theorem bezout (k : ℕ) (h z : ℂ) :
    let D := h^(k+1)*(1-h)^3
    let R := D+2+2*z
    3*(1-h)*R*(pair k h z).1 + (z*R-4)*(pair k h z).2 =
      h^(k+1)*(3*(1-h)^4*(4+D)) := by
  simp only [pair]
  ring

theorem obstruction (k : ℕ) (h : ℂ) :
    pair k h 1 = (h^(k+1)*(1-h)^3,0) := by simp [pair]

def Z (i : ℕ) (h w : ℂ) := (1-h)*(1+Sharp.point i h w)

theorem nested (i : ℕ) (h w : ℂ) : Z (i+1) h w = Z i h (1+h*w) := by
  rw [Z,Z,Sharp.nested]

theorem residual (i : ℕ) (h w : ℂ) : Z i h w - 1 = h^(i+1)*(w-1-h*w) := by
  have he := Sharp.diff i h w
  unfold Z Sharp.point at *
  rw [pow_succ]
  linear_combination h*he

def profile (k i : ℕ) (h w : ℂ) : ℂ × ℂ :=
  (h^(i+1)*(w-1-h*w)^2*(Z i h w+2)+h^(k-i)*(1-h)^3,
   -3*(1-h)*(w-1-h*w)*(Z i h w+1))

theorem normalize {i k : ℕ} (hi : i ≤ k) (h w : ℂ) :
    pair k h (Z i h w) = h^(i+1) • profile k i h w := by
  have exp : h^(k+1) = h^(i+1)*h^(k-i) := by rw [← pow_add]; congr 1; omega
  ext1 <;> simp only [pair,profile,Prod.smul_fst,Prod.smul_snd,smul_eq_mul,residual,exp] <;> ring

def initial (k i : ℕ) (w : ℂ) : ℂ × ℂ :=
  (if i = k then 1 else 0, -6*(w-1))

theorem at_zero {i k : ℕ} (hi : i ≤ k) (w : ℂ) :
    profile k i 0 w = initial k i w := by
  rcases hi.eq_or_lt with rfl | lt
  · simp [profile,initial,Z,Sharp.point]; ring
  · simp [profile,initial,Z,Sharp.point,lt.ne,zero_pow (Nat.sub_pos_of_lt lt).ne']; ring

theorem limit {i k : ℕ} (hi : i ≤ k) (w : ℂ) :
    Tendsto (fun h : ℂ => (h^(i+1))⁻¹ • pair k h (Z i h w))
      (𝓝[≠] 0) (𝓝 (initial k i w)) := by
  have continuous : Continuous (fun h : ℂ => profile k i h w) := by
    unfold profile Z Sharp.point Sharp.U
    fun_prop
  rw [← at_zero hi]
  apply ((continuous.tendsto 0).mono_left nhdsWithin_le_nhds).congr'
  filter_upwards [self_mem_nhdsWithin] with h hn
  have ne : h ≠ 0 := hn
  rw [normalize hi,inv_smul_smul₀ (pow_ne_zero _ ne)]

theorem chain (k : ℕ) :
    (∀ i < k, ∀ w, initial k i w = 0 ↔ w = 1) ∧
    (∀ w, (initial k k w).1 = 1) ∧ initial k k 0 ≠ initial k k 1 ∧
    k+1 = 1+1*((k+1)-1) := by
  refine ⟨?_,by simp [initial],by norm_num [initial],by omega⟩
  intro i hi w
  simp [initial,hi.ne,Prod.ext_iff,sub_eq_zero]

end CubicKP
namespace Waves
variable {d B : ℕ} (s : State d B)

/-- Integral time exponents force a whole empty open interval between
    consecutive slices on the one-third similarity lattice. -/
theorem third_gap (hg : s.G.Integral 1) (ha : s.A = 0) (hb : s.edge.b = 1/3) :
    ∀ u, cost s < u → u < cost s+1/3 → s.G.slice s.edge.b u = 0 := by
  intro u lo hi
  apply ext_pair
  intro j
  rw [Series.slice_coeff]
  change _ = 0
  by_contra hz
  obtain ⟨k,hk⟩ := hg _ _ hz
  unfold cost at lo hi
  rw [ha,hb] at lo hi
  rw [hb] at hk
  have lt : (s.m:ℚ) < 3*k+j := by linarith
  have gt : 3*(k:ℚ)+j < s.m+1 := by linarith
  have lt' : s.m < 3*k+j := by exact_mod_cast lt
  have gt' : 3*k+j < s.m+1 := by exact_mod_cast gt
  omega

/-- Given the KdV leading pair and coprimality on the similarity chart,
    every second edge is terminal, including repeated derivative roots. -/
theorem kdv_depth (hg : s.G.Integral 1) (ha : s.A = 0) (hb : s.edge.b = 1/3)
    (base : s.p.1 = 0)
    (live : ∀ a : s.Child,
      (Resolution.coeffs (move (s.G.slice s.edge.b (cost s+1/3)) a) 0).1 ≠ 0) :
    ∀ a : s.Child, ((s.child a).m:ℚ)*((s.child a).edge.b-1/3) = 1/3 ∧
      IsEmpty (s.child a).Child := by
  intro a
  have step := last_zoom s a base (third_gap s hg ha hb) (live a)
  exact ⟨by have he := step.1; rw [hb] at he; exact he,step.2⟩

end Waves
