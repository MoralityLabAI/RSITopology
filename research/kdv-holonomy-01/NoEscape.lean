import Hierarchy

/- Uniform annular completeness. No differentiability, monotonicity or
   power-law hypothesis on the varying radius is used. -/
set_option autoImplicit false
noncomputable section
open Filter Topology Hierarchy
namespace NoEscape

/-- Input to one incoming chart in the parent coordinate. Use a common
    ramification of the parameter so the step L and all orders are integers. -/
structure Edge where
  m : ℕ
  L : ℕ
  I : Finset ℕ
  ν : ℕ → ℕ
  c : ℕ → ℝ → V
  w : ℝ → ℂ
  mem : m ∈ I
  top : ν m = 0
  nz : c m 0 ≠ 0
  cc : ∀ j ∈ I, Continuous (c j)
  cw : Continuous w
  wn : ∀ θ, w θ ≠ 0
  face : ∀ j ∈ I, L*m ≤ ν j + L*j

abbrev Params := ℝ × ℝ × ℝ
namespace Edge
variable (E : Edge)

/-- Independent small variables are t, r, q. On the physical slice q*r=t^L. -/
def factor (j : ℕ) (p : Params) : ℝ :=
  if j < E.m then p.1^(E.ν j-E.L*(E.m-j))*p.2.2^(E.m-j)
  else p.1^E.ν j*p.2.1^(j-E.m)

def col (j : ℕ) (p : Params × ℝ) : V :=
  E.factor j p.1 • ((E.w p.2)^j • E.c j p.1.1)

def F (p : Params × ℝ) : V := ∑ j ∈ E.I, E.col j p
def D (p : Params × ℝ) : V := ∑ j ∈ E.I, (j:ℝ) • E.col j p

theorem factor_identity {t r q : ℝ} (hq : q*r=t^E.L) {j : ℕ} (hj : j ∈ E.I) :
    r^E.m * E.factor j (t,r,q) = t^E.ν j * r^j := by
  unfold factor
  split
  · next lt =>
    have le : E.L*(E.m-j) ≤ E.ν j := by
      rw [Nat.mul_sub]
      have := E.face j hj
      omega
    have ht : t^(E.ν j-E.L*(E.m-j)) * (q*r)^(E.m-j) = t^E.ν j := by
      rw [hq, ← pow_mul, ← pow_add, Nat.sub_add_cancel le]
    have hr : r^(E.m-j)*r^j = r^E.m := by rw [← pow_add, Nat.sub_add_cancel lt.le]
    dsimp
    rw [← ht, ← hr, mul_pow]
    ring
  · next ge =>
    have hr : r^E.m*r^(j-E.m) = r^j := by rw [← pow_add, Nat.add_sub_of_le (by omega)]
    dsimp
    rw [← hr]
    ring

theorem vanishes (j : ℕ) (hj : j ≠ E.m) : E.factor j 0 = 0 := by
  unfold factor
  rcases lt_or_gt_of_ne hj with h|h
  · simp [h,zero_pow (Nat.sub_pos_of_lt h).ne']
  · simp [not_lt.mpr h.le,zero_pow (Nat.sub_pos_of_lt h).ne']

/-- A three-variable limit captures *all* intermediate radii,
    including radii with logarithmic or oscillatory corrections. -/
theorem joint : Tendsto (boundary E.F E.D) (𝓝 (0:Params)) (𝓝 (E.m:ℝ)) := by
  have ct : ∀ j ∈ E.I, Continuous (E.col j) := by
    intro j hj
    have hc := E.cc j hj
    have hw := E.cw
    have cf : Continuous (E.factor j) := by
      unfold factor
      by_cases h : j < E.m
      · simp only [ite_eq_left h]; fun_prop
      · simp only [ite_eq_right h]; fun_prop
    unfold col
    fun_prop
  have off : ∀ θ j, j ∈ E.I → j ≠ E.m → E.col j (0,θ) = 0 := by
    intro θ j _ hj
    simp only [col, E.vanishes j hj, zero_smul]
  have hv : ∀ θ, E.F (0,θ) = E.col E.m (0,θ) :=
    fun θ => Finset.sum_eq_single_of_mem E.m E.mem (off θ)
  apply monomial_flux
  · exact continuous_finsetSum E.I ct
  · exact continuous_finsetSum E.I fun j hj => (ct j hj).const_smul (j:ℝ)
  · intro θ
    rw [hv]
    have hf : E.factor E.m 0 = 1 := by simp [factor,E.top]
    simp only [col, hf, one_smul]
    exact smul_ne_zero (pow_ne_zero _ (E.wn θ)) E.nz
  · intro θ
    rw [hv]
    exact Finset.sum_eq_single_of_mem E.m E.mem
      (fun j hj hn => by rw [off θ j hj hn, smul_zero])

/-- Unit disk in the rescaled coordinate. Both traces refer to the
    normalized frame. The polar hypotheses are those of KDV-03. -/
def Match (p : Params) (f : Polar) : Prop :=
  ∀ θ, f.S (1,θ) = size (E.F (p,θ)) ∧ f.R (1,θ) = dot (E.F (p,θ)) (E.D (p,θ))

theorem boundary_eq {p : Params} {f : Polar} (h : E.Match p f) :
    disk f = boundary E.F E.D p := by
  rw [disk_eq]
  apply intervalIntegral.integral_congr
  intro θ _
  dsimp only
  rw [(h θ).1,(h θ).2]

/-- A single tolerance controls every radius in the whole neck,
    uniformly up to both shrinking cutoffs. -/
theorem uniform {ε : ℝ} (he : 0 < ε) :
    ∃ δ : ℝ, 0 < δ ∧ ∀ (t r q : ℝ) (f : Polar),
      |t| < δ → |r| < δ → |q| < δ → E.Match (t,r,q) f →
        |disk f - (E.m:ℝ)| < ε := by
  obtain ⟨δ,hδ,h⟩ := Metric.tendsto_nhds_nhds.mp E.joint ε he
  refine ⟨δ,hδ,?_⟩
  intro t r q f ht hr hq hf
  have lt : dist (t,r,q) (0:Params) < δ := by
    simp [ht,hr,hq]
  rw [E.boundary_eq hf, ← Real.dist_eq]
  exact h lt

theorem moving {ι : Type} {l : Filter ι} {t r q : ι → ℝ} {f : ι → Polar}
    (ht : Tendsto t l (𝓝 0)) (hr : Tendsto r l (𝓝 0)) (hq : Tendsto q l (𝓝 0))
    (hf : ∀ᶠ i in l, E.Match (t i,r i,q i) (f i)) :
    Tendsto (fun i => disk (f i)) l (𝓝 (E.m:ℝ)) := by
  have p : Tendsto (fun i => (t i,r i,q i)) l (𝓝 (0:Params)) :=
    ht.prodMk_nhds (hr.prodMk_nhds hq)
  apply (E.joint.comp p).congr'
  filter_upwards [hf] with i hi
  exact (E.boundary_eq hi).symm

/-- Any positive submass between two admissible moving cuts tends to zero. -/
theorem no_escape {ι : Type} {l : Filter ι} {t r R q Q mass : ι → ℝ} {f g : ι → Polar}
    (ht : Tendsto t l (𝓝 0))
    (hr : Tendsto r l (𝓝 0)) (hq : Tendsto q l (𝓝 0))
    (hR : Tendsto R l (𝓝 0)) (hQ : Tendsto Q l (𝓝 0))
    (hf : ∀ᶠ i in l, E.Match (t i,r i,q i) (f i))
    (hg : ∀ᶠ i in l, E.Match (t i,R i,Q i) (g i))
    (hs : ∀ᶠ i in l, 0 ≤ mass i ∧ mass i ≤ disk (g i) - disk (f i)) :
    Tendsto mass l (𝓝 0) := by
  have h := (E.moving ht hR hQ hg).sub (E.moving ht hr hq hf)
  rw [sub_self] at h
  exact tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds h
    (hs.mono fun _ h => h.1) (hs.mono fun _ h => h.2)
end Edge
end NoEscape
namespace NoEscape
namespace Edge
variable (E : Edge)

/-- Raw polynomial and Euler columns before dividing by r^m. -/
def raw (t r θ : ℝ) (j : ℕ) : V :=
  (t^E.ν j*r^j) • (E.w θ ^ j • E.c j t)

theorem columns {t r q : ℝ} (hq : q*r = t^E.L) (θ : ℝ) :
    (∑ j ∈ E.I, E.raw t r θ j) = r^E.m • E.F ((t,r,q),θ) ∧
    (∑ j ∈ E.I, (j:ℝ) • E.raw t r θ j) = r^E.m • E.D ((t,r,q),θ) := by
  have h : ∀ j ∈ E.I, E.raw t r θ j = r^E.m • E.col j ((t,r,q),θ) := by
    intro j hj
    simp only [raw, col, ← mul_smul, E.factor_identity hq hj]
  constructor
  · rw [F,Finset.smul_sum]
    exact Finset.sum_congr rfl h
  · rw [D,Finset.smul_sum]
    refine Finset.sum_congr rfl (fun j hj => ?_)
    rw [h j hj, smul_comm]

/-- Express the projected flux directly in the two unnormalized columns. -/
def rawFlux (t r : ℝ) : ℝ := ∫ θ in (0:ℝ)..1,
  dot (∑ j ∈ E.I, E.raw t r θ j) (∑ j ∈ E.I, (j:ℝ) • E.raw t r θ j) /
  size (∑ j ∈ E.I, E.raw t r θ j)

theorem raw_eq {t r q : ℝ} (hr : r ≠ 0) (hq : q*r = t^E.L) :
    E.rawFlux t r = boundary E.F E.D (t,r,q) := by
  have scale : ∀ (v w : V) (a : ℝ), dot (a • v) (a • w) = a^2*dot v w := by
    intro v w a
    simp only [dot,Prod.smul_fst,Prod.smul_snd,Complex.smul_re,Complex.smul_im,smul_eq_mul]
    ring
  apply intervalIntegral.integral_congr
  intro θ _
  dsimp only
  rw [(E.columns hq θ).1,(E.columns hq θ).2, size, scale, scale]
  exact mul_div_mul_left _ _ (pow_ne_zero _ (pow_ne_zero _ hr))

/-- This form takes the original coefficients and arbitrary moving radii.
    There is no hypothesis about intermediate disk limits or polar data. -/
theorem raw_limit {ι : Type} {l : Filter ι} {t r : ι → ℝ}
    (ht : Tendsto t l (𝓝 0)) (hr : Tendsto r l (𝓝 0))
    (hn : ∀ᶠ i in l, r i ≠ 0)
    (hq : Tendsto (fun i => (t i)^E.L/r i) l (𝓝 0)) :
    Tendsto (fun i => E.rawFlux (t i) (r i)) l (𝓝 (E.m:ℝ)) := by
  have p : Tendsto (fun i => (t i,r i,(t i)^E.L/r i)) l (𝓝 (0:Params)) :=
    ht.prodMk_nhds (hr.prodMk_nhds hq)
  apply (E.joint.comp p).congr'
  filter_upwards [hn] with i hi
  exact (E.raw_eq hi (div_mul_cancel₀ _ hi)).symm

end Edge

/-- Finitely many necks, arbitrary positive submass, simultaneous cuts.
    A positive patch missed by every component would contradict this limit. -/
theorem global_no_escape {ι J : Type} {l : Filter ι} (I : Finset J)
    (E : J → Edge) (t r R : J → ι → ℝ) (mass : ι → ℝ)
    (ht : ∀ j ∈ I, Tendsto (t j) l (𝓝 0))
    (hr : ∀ j ∈ I, Tendsto (r j) l (𝓝 0))
    (hR : ∀ j ∈ I, Tendsto (R j) l (𝓝 0))
    (hn : ∀ j ∈ I, ∀ᶠ i in l, r j i ≠ 0 ∧ R j i ≠ 0)
    (hq : ∀ j ∈ I, Tendsto (fun i => (t j i)^(E j).L/r j i) l (𝓝 0))
    (hQ : ∀ j ∈ I, Tendsto (fun i => (t j i)^(E j).L/R j i) l (𝓝 0))
    (hs : ∀ᶠ i in l, 0 ≤ mass i ∧ mass i ≤ ∑ j ∈ I,
      ((E j).rawFlux (t j i) (R j i) - (E j).rawFlux (t j i) (r j i))) :
    Tendsto mass l (𝓝 0) := by
  have each : ∀ j ∈ I, Tendsto (fun i =>
      (E j).rawFlux (t j i) (R j i) - (E j).rawFlux (t j i) (r j i)) l (𝓝 0) := by
    intro j hj
    have u := (E j).raw_limit (ht j hj) (hR j hj) ((hn j hj).mono fun _ p => p.2) (hQ j hj)
    have v := (E j).raw_limit (ht j hj) (hr j hj) ((hn j hj).mono fun _ p => p.1) (hq j hj)
    simpa only [sub_self] using u.sub v
  have h := tendsto_finsetSum I each
  simp only [Finset.sum_const_zero] at h
  exact tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds h
    (hs.mono fun _ p => p.1) (hs.mono fun _ p => p.2)
end NoEscape
