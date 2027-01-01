import Visibility
import NoEscape

/- Connect each formally generated edge to the analytic annulus theorem.
   Only the coefficient units and their regularity are analytic data. -/
set_option autoImplicit false
noncomputable section
open Polynomial Hierarchy Filter Topology
namespace Resolution

theorem grid_multiple {m : ℕ} {q : ℚ} (h : Grid m q) (n : ℕ) : Grid (n*m) q := by
  obtain ⟨k,hk⟩ := h
  exact ⟨n*k,by rw [Nat.cast_mul,Nat.cast_mul,mul_assoc,hk]⟩

theorem grid_one {q : ℚ} (hq : 0 ≤ q) : ∃ m : ℕ, 0 < m ∧ Grid m q := by
  have hn : 0 ≤ q.num := Rat.num_nonneg.mpr hq
  refine ⟨q.den,q.den_pos,q.num.toNat,?_⟩
  have he : (q.num.toNat:ℚ) = (q.num:ℚ) := by exact_mod_cast Int.toNat_of_nonneg hn
  rw [he,mul_comm]
  symm
  exact (div_eq_iff (by exact_mod_cast q.den_ne_zero : (q.den:ℚ) ≠ 0)).mp
    (Rat.num_div_den q)

theorem grid_finite (I : Finset ℕ) (f : ℕ → ℚ) (hf : ∀ j ∈ I, 0 ≤ f j) :
    ∃ M : ℕ, 0 < M ∧ ∀ j ∈ I, Grid M (f j) := by
  classical
  induction I using Finset.induction_on with
  | empty => exact ⟨1,by decide,by simp⟩
  | @insert i I _ ih =>
    obtain ⟨m,hm,gm⟩ := ih (fun j hj => hf j (Finset.mem_insert_of_mem hj))
    obtain ⟨n,hn,gn⟩ := grid_one (hf i (Finset.mem_insert_self _ _))
    refine ⟨n*m,by positivity,?_⟩
    intro j hj
    rcases Finset.mem_insert.mp hj with rfl|h
    · rw [Nat.mul_comm]; exact grid_multiple gn m
    · exact grid_multiple (gm j h) n

namespace State
variable {d B : ℕ} (s : State d B)

/-- Clearing denominators at the parent scale gives the exact normalized
    orders of E, including the exponent of the next chart. -/
structure Rates where
  M : ℕ
  L : ℕ
  I : Finset ℕ
  v : ℕ → ℚ
  ν : ℕ → ℕ
  positive : 0 < M
  spacing : (M:ℚ)*(s.edge.b-s.r) = L
  support : ∀ j, j ∈ I ↔ ∃ u, s.G.c j u ≠ 0
  lead : ∀ j ∈ I, s.G.c j (v j) ≠ 0
  least : ∀ j u, s.G.c j u ≠ 0 → v j ≤ u
  ord : ∀ j ∈ I, (M:ℚ)*(v j+j*s.r-(s.A+s.m*s.r)) = ν j
  mem : s.m ∈ I
  top : ν s.m = 0
  face : ∀ j ∈ I, L*s.m ≤ ν j + L*j

theorem has_rates : Nonempty s.Rates := by
  classical
  obtain ⟨T,_,mem,hv,hle⟩ := s.G.table s.pivot s.credit.1 s.integral s.cap
  have live : ∀ j ∈ T.I, s.G.c j (T.ν j) ≠ 0 := by
    intro j hj; rw [← hv j hj]; exact T.live j hj
  let f := fun j : ℕ => T.ν j+j*s.r-(s.A+s.m*s.r)
  have pos : ∀ j ∈ T.I, 0 ≤ f j := fun j hj => sub_nonneg.mpr
    ((Series.below_empty _ _ _).mp s.pivot.empty _ _ (live j hj))
  obtain ⟨m,hm,hf⟩ := grid_finite T.I f pos
  obtain ⟨l,hl,hl'⟩ := grid_one (sub_nonneg.mpr s.grow.le)
  obtain ⟨L,hL⟩ := grid_multiple hl' m
  rw [Nat.mul_comm m l] at hL
  let M := l*m
  have hM : 0 < M := Nat.mul_pos hl hm
  have eq : ∀ j, ∃ n : ℕ, j ∈ T.I → (M:ℚ)*f j = n := by
    intro j
    by_cases hj : j ∈ T.I
    · obtain ⟨n,hn⟩ := grid_multiple (hf j hj) l
      exact ⟨n,fun _ => hn⟩
    · exact ⟨0,fun h => (hj h).elim⟩
  choose ν hν using eq
  refine ⟨⟨M,L,T.I,T.ν,ν,hM,hL,mem,live,hle,hν,T.peak,?_,?_⟩⟩
  · have h := hν _ T.peak
    simp [f,T.pivot] at h
    exact_mod_cast h.symm
  · intro j hj
    have le := (Series.below_empty _ _ _).mp s.front.1 _ _ (live j hj)
    have aux : (L:ℚ)*s.m ≤ ν j + (L:ℚ)*j := by
      rw [← hν j hj, ← hL]
      unfold f M
      linarith [mul_le_mul_of_nonneg_left le (Nat.cast_nonneg (α := ℚ) (l*m))]
    exact_mod_cast aux

namespace Rates
variable {s : State d B} (a : s.Rates)

theorem step_pos : 0 < a.L := by
  have h := mul_pos (Nat.cast_pos.mpr a.positive : 0 < (a.M:ℚ)) (sub_pos.mpr s.grow)
  rw [a.spacing] at h
  exact_mod_cast h

/-- Continuous units of the oriented joint coefficients after extraction
    of the powers. For a circle w is the unit complex direction. -/
structure Units where
  c : ℕ → ℝ → V
  w : ℝ → ℂ
  initial : ∀ j ∈ a.I, c j 0 = s.G.c j (a.v j)
  cc : ∀ j ∈ a.I, Continuous (c j)
  cw : Continuous w
  wn : ∀ θ, w θ ≠ 0

def realize (u : a.Units) : NoEscape.Edge where
  m := s.m
  L := a.L
  I := a.I
  ν := a.ν
  c := u.c
  w := u.w
  mem := a.mem
  top := a.top
  nz := by rw [u.initial _ a.mem]; exact a.lead _ a.mem
  cc := u.cc
  cw := u.cw
  wn := u.wn
  face := a.face

end Rates
end State
end Resolution
namespace Resolution.State

variable {d B : ℕ} {ι : Type} {l : Filter ι}

/-- The smaller cut is closer to the incoming component. The larger cut
    is closer to its parent. The entire gap is omitted from capture. -/
structure Observation (s : State d B) (l : Filter ι) where
  a : s.Rates
  u : a.Units
  t : ι → ℝ
  small : ι → ℝ
  large : ι → ℝ
  ht : Tendsto t l (𝓝 0)
  hs : Tendsto small l (𝓝 0)
  hl : Tendsto large l (𝓝 0)
  ordered : ∀ᶠ i in l, 0 < small i ∧ small i ≤ large i
  qs : Tendsto (fun i => t i ^ a.L / small i) l (𝓝 0)
  ql : Tendsto (fun i => t i ^ a.L / large i) l (𝓝 0)

namespace Observation
variable {s : State d B} (o : Observation s l)

def inner (i : ι) := (o.a.realize o.u).rawFlux (o.t i) (o.small i)
def outer (i : ι) := (o.a.realize o.u).rawFlux (o.t i) (o.large i)

theorem inner_limit : Tendsto o.inner l (𝓝 (s.m:ℝ)) :=
  (o.a.realize o.u).raw_limit o.ht o.hs (o.ordered.mono fun _ h => h.1.ne') o.qs

theorem outer_limit : Tendsto o.outer l (𝓝 (s.m:ℝ)) :=
  (o.a.realize o.u).raw_limit o.ht o.hl (o.ordered.mono fun _ h => (h.1.trans_le h.2).ne') o.ql

end Observation

variable (obs : ∀ s : State d B, Observation s l)

def core (s : State d B) (i : ι) : ℝ :=
  (obs s).inner i - ∑ a : s.Child, (obs (s.child a)).outer i

theorem core_limit (s : State d B) :
    Tendsto (core obs s) l (𝓝 (dimension (reduced s.p):ℝ)) := by
  have h := (obs s).inner_limit.sub (tendsto_finsetSum (Finset.univ : Finset s.Child)
    (fun a _ => (obs (s.child a)).outer_limit))
  have cost : dimension (reduced s.p) + (∑ a : s.Child, (s.child a).m) = s.m := by
    have eq : (∑ a : s.Child, weight s.p a) = ∑ a ∈ holes s.p, weight s.p a :=
      Finset.sum_attach (holes s.p) (weight s.p)
    change dimension (reduced s.p) + (∑ a : s.Child, weight s.p a) = s.m
    rw [eq,budget s.front.2.2]
    exact s.edge.degree
  have hc : (dimension (reduced s.p):ℝ) + ∑ a : s.Child, ((s.child a).m:ℝ) = s.m := by
    exact_mod_cast cost
  rw [← hc,add_sub_cancel_right] at h
  exact h

set_option maxHeartbeats 650000 in
def captured : Tree d B → ι → ℝ
  | .node s f, i => core obs s i + ∑ a : s.Child, captured (f a) i

/- Sum the exclusive contributions of all components of the resolved
    input. Every gap between the two cuts of an edge has been left out. -/
set_option maxHeartbeats 650000 in
theorem capture_limit (s : State d B) :
    Tendsto (captured obs s.resolve) l (𝓝 (s.m:ℝ)) := by
  induction s using (terminates (d:=d) (B:=B)).induction with
  | h s ih =>
    have each : ∀ a : s.Child, Tendsto (captured obs (s.child a).resolve) l
        (𝓝 (weight s.p a:ℝ)) := fun a => ih _ ⟨a,rfl⟩
    have sum := (core_limit obs s).add (tendsto_finsetSum Finset.univ (fun a _ => each a))
    have eq : (∑ a : s.Child, weight s.p a) = ∑ a ∈ holes s.p, weight s.p a :=
      Finset.sum_attach (holes s.p) (weight s.p)
    rw [← Nat.cast_sum,← Nat.cast_add,eq,budget s.front.2.2] at sum
    rw [show dimension s.p = s.m from s.edge.degree] at sum
    rw [resolve]
    change Tendsto (fun i => captured obs (.node s (fun a => (s.child a).resolve)) i) _ _
    simp only [captured]
    exact sum

/-- No nonnegative part of the omitted flux can have a positive limit.
    For physical cut disks use the common projected curvature measure. -/
theorem no_escape (s : State d B) (lost : ι → ℝ)
    (h : ∀ᶠ i in l, 0 ≤ lost i ∧ lost i ≤ (obs s).outer i - captured obs s.resolve i) :
    Tendsto lost l (𝓝 0) := by
  have total := (obs s).outer_limit.sub (capture_limit obs s)
  rw [sub_self] at total
  exact tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds total
    (h.mono fun _ h => h.1) (h.mono fun _ h => h.2)

end Resolution.State
