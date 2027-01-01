import Resolution
import Mathlib.Algebra.Ring.GeomSum

/- Extremizers for d ≥ 1 and B=k+1. Follow the root z/(1-z), t=z^d.
   Index i starts at zero. Thus the physical scale is t^((i+1)/d). -/
set_option autoImplicit false
noncomputable section
open Filter Topology Finset
namespace Sharp

def witness (d k : ℕ) (t x : ℂ) : ℂ × ℂ := (x^d - t*(1+x)^d, t^(k+1))
def U (i : ℕ) (z w : ℂ) := (∑ j ∈ range i, z^j) + z^i*w
def point (i : ℕ) (z w : ℂ) := z*U i z w

theorem nested (i : ℕ) (z w : ℂ) :
    point (i+1) z w = point i z (1+z*w) := by
  simp only [point,U,sum_range_succ,pow_succ]
  ring

theorem diff (i : ℕ) (z w : ℂ) :
    U i z w - (1 + point i z w) = z^i * (w-1-z*w) := by
  unfold point U
  linear_combination -(geom_sum_mul z i)

def form (d k i : ℕ) (z w : ℂ) : ℂ × ℂ :=
  ((∑ j ∈ range d, (U i z w)^j * (1+point i z w)^(d-1-j))*(w-1-z*w),
   z^(d*k-i))

theorem normalize {d k i : ℕ} (hi : i ≤ d*k) (z w : ℂ) :
    witness d k (z^d) (point i z w) = z^(d+i) • form d k i z w := by
  ext1
  · simp only [witness,form,Prod.smul_fst,smul_eq_mul]
    have h := geom_sum₂_mul (U i z w) (1+point i z w) d
    rw [diff] at h
    rw [show (point i z w)^d = z^d*(U i z w)^d by rw [point,mul_pow], pow_add]
    linear_combination -z^d*h
  · simp only [witness,form,Prod.smul_snd,smul_eq_mul,← pow_add,← pow_mul]
    congr 1
    rw [Nat.mul_add,Nat.mul_one,Nat.add_assoc,Nat.add_sub_of_le hi,Nat.add_comm]

def initial (d k i : ℕ) (w : ℂ) : ℂ × ℂ :=
  (if i = 0 then w^d-1 else (d:ℂ)*(w-1), if i = d*k then 1 else 0)

theorem at_zero {d k i : ℕ} (hi : i ≤ d*k) (w : ℂ) :
    form d k i 0 w = initial d k i w := by
  ext1
  · by_cases hz : i = 0
    · subst i
      simpa [form,initial,U,point] using geom_sum₂_mul w 1 d
    · have h : U i 0 w = 1 := by
        have hs := diff i 0 w
        simp [point,zero_pow hz] at hs
        exact sub_eq_zero.mp hs
      simp [form,initial,h,hz,point]
  · rcases hi.eq_or_lt with h|h
    · simp [form,initial,h]
    · simp [form,initial,h.ne, zero_pow (Nat.sub_pos_of_lt h).ne']

theorem chart_limit {d k i : ℕ} (hi : i ≤ d*k) (w : ℂ) :
    Tendsto (fun z : ℂ => (z^(d+i))⁻¹ • witness d k (z^d) (point i z w))
      (𝓝[≠] 0) (𝓝 (initial d k i w)) := by
  have h : Continuous (fun z => form d k i z w) := by
    unfold form point U
    fun_prop
  rw [← at_zero hi]
  apply ((h.tendsto 0).mono_left nhdsWithin_le_nhds).congr'
  filter_upwards [self_mem_nhdsWithin] with z hz
  have hn : z ≠ 0 := hz
  rw [normalize hi,inv_smul_smul₀ (pow_ne_zero _ hn)]

theorem chain {d k : ℕ} (hd : 0 < d) :
    (∀ i < d*k, initial d k i 1 = 0 ∧ initial d k i 0 ≠ 0) ∧
    (∀ w, (initial d k (d*k) w).2 = 1) ∧
    initial d k (d*k) 0 ≠ initial d k (d*k) 1 ∧
    d*k+1+d = d*(k+1)+1 := by
  have hd' : (d:ℂ) ≠ 0 := by exact_mod_cast hd.ne'
  refine ⟨?_,by simp [initial],?_,by rw [Nat.mul_add,Nat.mul_one]; omega⟩
  · intro i hi
    constructor
    · simp [initial,hi.ne,Prod.mk_zero_zero]
    · intro he
      have h := congrArg Prod.fst he
      by_cases hz : i = 0 <;> simp [initial,hz,zero_pow hd.ne',hd'] at h
  · intro he
    have h := congrArg Prod.fst he
    by_cases hz : d*k = 0 <;> simp only [initial,hz,ite_true,ite_false] at h <;>
      simp [zero_pow hd.ne',hd'] at h

end Sharp
