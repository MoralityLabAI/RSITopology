import Sharp
import Mathlib.Analysis.Calculus.Deriv.Slope
import Mathlib.Analysis.Calculus.Deriv.Comp
import Mathlib.Analysis.Calculus.Deriv.Prod
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Analysis.Calculus.Deriv.Pow

/- The moduli family at y=t=0. K is the ramification, L=l+2.
   Work near the nonzero direction 1. Multiplication by x is harmless
   there after removing the common z, with h=z^K and x=zU. -/
set_option autoImplicit false
noncomputable section
open Filter Topology
namespace KPFamilies

def F (K : ℕ) (h x : ℂ) := x^K-h*(1+x)^K
def p (K : ℕ) (x : ℂ) := (1+x)^(K-1)
def R (K l : ℕ) (h x : ℂ) := F K h x ^ 2 + h^(l+2)
def D (K l : ℕ) (h x : ℂ) := p K x ^ 2 + h^l
def T (K l : ℕ) (h x : ℂ) := p K x * F K h x + h*h^l
def S (K l : ℕ) (h x : ℂ) := T K l h x + 2*K*(h*D K l h x+p K x*F K h x)

/-- r=0 uses x times the jet for R, r=1 the jet for xR. -/
def line (K l : ℕ) (r h x : ℂ) : ℂ × ℂ :=
  (x*R K l h x, -(r*R K l h x+2*K*F K h x*(F K h x+h*p K x)))

theorem odd_identity (K l : ℕ) (h x : ℂ) :
    2*K*(h*D K l h x+p K x*F K h x)*R K l h x +
      T K l h x*(line K l 0 h x).2 = 2*K*h^(l+3)*D K l h x := by
  simp only [line,R,T,D,pow_add]
  ring

theorem even_identity (K l : ℕ) (h x ρ : ℂ) :
    (h*S K l h x-ρ*(line K l 1 h x).2)*R K l h x +
      (h*T K l h x+ρ*R K l h x)*(line K l 1 h x).2 =
      2*K*h^(l+4)*D K l h x := by
  simp only [S,line,R,T,D,pow_add]
  ring

theorem even_at_zero {K : ℕ} (hk : 0 < K) (l : ℕ) (h : ℂ) :
    (1+h^l)*h*S K l h 0 -
      (1-(1+2*K)*h^l)*(line K l 1 h 0).2 = 0 := by
  simp only [S,line,R,T,D,F,p,zero_pow hk.ne',add_zero,one_pow,pow_add]
  ring

def X := Sharp.point
def W (K i : ℕ) (z w : ℂ) := (Sharp.form K 0 i z w).1

theorem displacement {K : ℕ} (hk : 0 < K) (i : ℕ) (z w : ℂ) :
    F K (z^K) (X i z w) = z^(K+i)*W K i z w := by
  have he := Sharp.normalize (d:=K) (k:=i) (i:=i) (by
    simpa [Nat.mul_comm] using Nat.le_mul_of_pos_left i hk) z w
  exact congrArg Prod.fst he

def scaledR (K l i : ℕ) (z w : ℂ) :=
  z^i*W K i z w ^ 2+z^(K*l-i)

def chart (K l i : ℕ) (r z w : ℂ) : ℂ × ℂ :=
  (X i z w*scaledR K l i z w,
   -(r*scaledR K l i z w+2*K*W K i z w*(z^i*W K i z w+p K (X i z w))))

theorem normalize {K l i : ℕ} (hk : 0 < K) (hi : i ≤ K*l) (r z w : ℂ) :
    line K l r (z^K) (X i z w) = z^(2*K+i) • chart K l i r z w := by
  have hp : (z^K)^(l+2) = z^K*z^K*z^i*z^(K*l-i) := by
    rw [← pow_mul,← pow_add,← pow_add,← pow_add]
    congr 1
    rw [Nat.mul_add,Nat.mul_two]
    omega
  ext1 <;> simp only [line,chart,R,scaledR,Prod.smul_fst,Prod.smul_snd,smul_eq_mul,
    displacement hk,hp,pow_add,pow_mul] <;> ring

def limitPair (K l i : ℕ) (r w : ℂ) : ℂ × ℂ :=
  (0, if i = 0 then -(r*(w^K-1)^2+2*K*(w^K-1)*w^K)
    else -((if i = K*l then r else 0)+2*(K:ℂ)^2*(w-1)))

theorem at_zero {K l i : ℕ} (hk : 0 < K) (hl : 0 < l) (hi : i ≤ K*l) (r w : ℂ) :
    chart K l i r 0 w = limitPair K l i r w := by
  have hw : W K i 0 w = if i = 0 then w^K-1 else (K:ℂ)*(w-1) :=
    congrArg Prod.fst (Sharp.at_zero (d:=K) (k:=i) (i:=i)
      (Nat.le_mul_of_pos_left i hk) w)
  have hx : X i 0 w = 0 := by simp [X,Sharp.point]
  by_cases hz : i = 0
  · subst i
    simp [chart,limitPair,scaledR,hw,hx,p,zero_pow (Nat.mul_pos hk hl).ne']
  rcases hi.eq_or_lt with eq|lt
  · simp [chart,limitPair,scaledR,hw,hx,p,hz,zero_pow hz,← eq]
    ring
  · simp [chart,limitPair,scaledR,hw,hx,p,hz,zero_pow hz,lt.ne,
      zero_pow (Nat.sub_pos_of_lt lt).ne']
    ring

theorem chart_limit {K l i : ℕ} (hk : 0 < K) (hl : 0 < l) (hi : i ≤ K*l) (r w : ℂ) :
    Tendsto (fun z : ℂ => (z^(2*K+i))⁻¹ • line K l r (z^K) (X i z w))
      (𝓝[≠] 0) (𝓝 (limitPair K l i r w)) := by
  have hc : Continuous (fun z : ℂ => chart K l i r z w) := by
    unfold chart scaledR p W X Sharp.form Sharp.point Sharp.U
    fun_prop
  rw [← at_zero hk hl hi]
  apply ((hc.tendsto 0).mono_left nhdsWithin_le_nhds).congr'
  filter_upwards [self_mem_nhdsWithin] with z hz
  have hn : z ≠ 0 := hz
  rw [normalize hk hi,inv_smul_smul₀ (pow_ne_zero _ hn)]

def finalRoot (K : ℕ) (r : ℂ) := 1-r/(2*(K:ℂ)^2)

theorem bridges {K l : ℕ} (hk : 2 ≤ K) (hl : 0 < l) {r : ℂ} (hr : r = 0 ∨ r = 1) :
    (∀ i < K*l, limitPair K l i r 1 = 0) ∧
    finalRoot K r ≠ 0 ∧ limitPair K l (K*l) r (finalRoot K r) = 0 ∧
    (∀ w, scaledR K l (K*l) 0 w = 1) := by
  have hK : 0 < K := by omega
  have nz : (K:ℂ) ≠ 0 := by exact_mod_cast hK.ne'
  have pos := (Nat.mul_pos hK hl).ne'
  refine ⟨fun i hi => ?_,?_,?_,fun w => ?_⟩
  · simp [limitPair,hi.ne,Prod.mk_zero_zero]
  · rcases hr with rfl|rfl
    · simp [finalRoot]
    · intro eq
      unfold finalRoot at eq
      field_simp at eq
      have bad : 2*(K:ℂ)^2 = 1 := by linear_combination eq
      have b : 2*K^2 = 1 := by exact_mod_cast bad
      omega
  · simp [limitPair,pos,finalRoot,Prod.ext_iff]
    field_simp
    ring
  · simp [scaledR,zero_pow pos]

end KPFamilies
namespace KPFamilies

/- Exact last, nonconstant chart. The undetermined constant only translates
    the final affine profile. -/
set_option maxHeartbeats 650000 in
theorem terminal {K l : ℕ} (hk : 2 ≤ K) (hl : 0 < l) {r : ℂ} (hr : r = 0 ∨ r = 1) :
    ∃ C : ℂ, ∀ w : ℂ,
      Tendsto (fun z : ℂ => (z^(2*K+K*l+1))⁻¹ •
        line K l r (z^K) (X (K*l) z (finalRoot K r+z*w)))
        (𝓝[≠] 0) (𝓝 ((1:ℂ), C - 2*(K:ℂ)^2*w)) := by
  let a := finalRoot K r
  let i := K*l
  let g : ℂ × ℂ → ℂ := fun u => (chart K l i r u.1 u.2).2
  have hK : 0 < K := by omega
  have nz : K*l ≠ 0 := (Nat.mul_pos hK hl).ne'
  have zero : g (0,a) = 0 := by
    change (chart K l (K*l) r 0 a).2 = 0
    rw [at_zero hK hl le_rfl,(bridges hk hl hr).2.2.1]
    rfl
  have dg : Differentiable ℂ g := by
    unfold g chart scaledR p W X Sharp.form Sharp.point Sharp.U
    fun_prop
  let L := fderiv ℂ g (0,a)
  have diff : HasFDerivAt g L (0,a) := (dg _).hasFDerivAt
  have axis : HasDerivAt (fun v : ℂ => ((0:ℂ),v)) (0,1) a :=
    (hasDerivAt_const a (0:ℂ)).prodMk (hasDerivAt_id' a)
  have slope : L (0,1) = -(2*(K:ℂ)^2) := by
    have deriv := diff.comp_hasDerivAt a axis
    apply deriv.unique
    have eq : g ∘ (fun v : ℂ => ((0:ℂ),v)) =
        fun v => -(r+2*(K:ℂ)^2*(v-1)) := by
      funext v
      change (chart K l (K*l) r 0 v).2 = _
      rw [at_zero hK hl le_rfl]
      simp only [limitPair,ite_eq_right nz,ite_true]
    rw [eq]
    simpa only [mul_one] using! ((((hasDerivAt_id' a).sub_const 1).const_mul (2*(K:ℂ)^2)).const_add r).neg
  refine ⟨L (1,0),fun w => ?_⟩
  have ray : HasDerivAt (fun z : ℂ => (z,a+z*w)) (1,w) (0:ℂ) := by
    simpa using (hasDerivAt_id' (0:ℂ)).prodMk
      (((hasDerivAt_id' (0:ℂ)).mul_const w).const_add a)
  have dl : L (1,w) = L (1,0)-2*(K:ℂ)^2*w := by
    rw [show ((1:ℂ),w) = (1,0)+w • ((0:ℂ),1) by ext <;> simp,map_add,map_smul,slope]
    simp only [smul_eq_mul]
    ring
  have ray' : HasFDerivAt g L ((fun z : ℂ => (z,a+z*w)) 0) := by simpa using diff
  have dy := hasDerivAt_iff_tendsto_slope_zero.mp (ray'.comp_hasDerivAt 0 ray)
  simp only [Function.comp_apply,zero_add,zero_mul,add_zero,zero,sub_zero,dl] at dy
  let val := fun z : ℂ => Sharp.U i z (a+z*w) * scaledR K l i z (a+z*w)
  have cv : Continuous val := by
    unfold val scaledR W Sharp.form Sharp.point Sharp.U
    fun_prop
  have init : val 0 = 1 := by
    have hu := Sharp.diff i 0 (a+0*w)
    have ni : i ≠ 0 := nz
    simp [Sharp.point,zero_pow ni] at hu
    unfold val
    rw [(bridges hk hl hr).2.2.2, mul_one]
    simpa using sub_eq_zero.mp hu
  have dx : Tendsto val (𝓝[≠] 0) (𝓝 (val 0)) := (cv.tendsto 0).mono_left nhdsWithin_le_nhds
  rw [init] at dx
  apply (dx.prodMk_nhds dy).congr'
  filter_upwards [self_mem_nhdsWithin] with z hz
  have hn : z ≠ 0 := hz
  rw [normalize hK (le_refl (K*l)),pow_succ, mul_inv_rev, mul_smul,
    inv_smul_smul₀ (pow_ne_zero _ hn)]
  ext1
  · change val z = z⁻¹ * (z * Sharp.U i z (a+z*w) * scaledR K l i z (a+z*w))
    rw [mul_assoc,inv_mul_cancel_left₀ hn]
  · rfl

end KPFamilies
namespace KPFamilies

/-- With the bridge count K*l+2 and an exponent l+C, no affine upper
    bound can have slope strictly below K, whatever its intercept. -/
theorem slope_obstruction (K C : ℕ) {q : ℚ} (hq : q < K) (a : ℚ) :
    ∃ l : ℕ, 0 < l ∧ q*(l+C)+a < (K:ℚ)*l+2 := by
  have pos := sub_pos.mpr hq
  obtain ⟨m,hm⟩ := exists_nat_gt ((q*C+a-2)/(K-q))
  have mul := (div_lt_iff₀ pos).mp hm
  refine ⟨m+1,by omega,?_⟩
  push_cast
  linarith

end KPFamilies
