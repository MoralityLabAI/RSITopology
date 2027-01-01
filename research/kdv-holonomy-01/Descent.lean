import Resolution
import Mathlib.Algebra.Polynomial.Taylor
import Mathlib.Algebra.Polynomial.AlgebraMap

/- Formal coefficient arrays. The parameter can have infinitely many
   terms. The x-degree is finite. Translation acts on the *whole* array. -/
set_option autoImplicit false
noncomputable section
open Polynomial
namespace Resolution

abbrev Pair := ℂ[X] × ℂ[X]
def coeffs (p : Pair) (j : ℕ) := (p.1.coeff j,p.2.coeff j)
def move (p : Pair) (a : ℂ) : Pair := (taylor a p.1, taylor a p.2)

theorem ext_pair {p q : Pair} (h : ∀ j, coeffs p j = coeffs q j) : p = q :=
  Prod.ext (Polynomial.ext fun j => congrArg Prod.fst (h j))
    (Polynomial.ext fun j => congrArg Prod.snd (h j))

theorem higher_term {p : ℂ[X]} {j : ℕ} {a : ℂ} (h : (taylor a p).coeff j ≠ 0) :
    ∃ i, j ≤ i ∧ p.coeff i ≠ 0 := by
  have hp : p ≠ 0 := by intro he; simp [he] at h
  refine ⟨p.natDegree,?_,leadingCoeff_ne_zero.mpr hp⟩
  by_contra! lt
  exact h (coeff_eq_zero_of_natDegree_lt (by rw [natDegree_taylor]; exact lt))

theorem higher_pair {p : Pair} {j : ℕ} {a : ℂ} (h : coeffs (move p a) j ≠ 0) :
    ∃ i, j ≤ i ∧ coeffs p i ≠ 0 := by
  by_cases h1 : (taylor a p.1).coeff j = 0
  · have h2 : (taylor a p.2).coeff j ≠ 0 := fun hh => h (Prod.ext h1 hh)
    obtain ⟨i,hi,hn⟩ := higher_term h2
    exact ⟨i,hi,fun he => hn (congrArg Prod.snd he)⟩
  obtain ⟨i,hi,hn⟩ := higher_term h1
  exact ⟨i,hi,fun he => hn (congrArg Prod.fst he)⟩

structure Series where
  D : ℕ
  c : ℕ → ℚ → ℂ × ℂ
  bound : ∀ j u, D < j → c j u = 0

namespace Series
variable (G : Series)

/-- The entire coefficient of t^u in G(t,t^b x). -/
def slice (b u : ℚ) : Pair :=
  (facePoly (Finset.range (G.D+1)) (fun j => (G.c j (u-j*b)).1),
   facePoly (Finset.range (G.D+1)) (fun j => (G.c j (u-j*b)).2))

theorem slice_coeff (b u : ℚ) (j : ℕ) :
    coeffs (G.slice b u) j = G.c j (u-j*b) := by
  simp only [coeffs,slice,faceCoeff,Finset.mem_range]
  split
  · rfl
  · next h => rw [G.bound j _ (by omega)]; rfl

/-- G(t,x+a t^b), keeping the spatial variable unscaled. -/
def shift (a : ℂ) (b : ℚ) : Series where
  D := G.D
  c j u := coeffs (move (G.slice b (u+j*b)) a) j
  bound j u h := by
    by_contra hn
    obtain ⟨i,hi,ne⟩ := higher_pair hn
    rw [G.slice_coeff] at ne
    exact ne (G.bound _ _ (by omega))

theorem shift_zero (b : ℚ) : G.shift 0 b = G := by
  have he : (G.shift 0 b).c = G.c := by
    funext j u
    change coeffs (move (G.slice b (u+j*b)) 0) j = _
    rw [show ∀ p, move p 0 = p by intro p; simp [move], G.slice_coeff,
      add_sub_cancel_right]
  cases G
  simp only [shift] at he
  simp only [shift, he]

theorem shift_slice (a : ℂ) (b u : ℚ) :
    (G.shift a b).slice b u = move (G.slice b u) a := by
  apply ext_pair
  intro j
  rw [slice_coeff]
  change coeffs (move (G.slice b (u-j*b+j*b)) a) j = _
  rw [sub_add_cancel]

def Integral (e : ℕ) := ∀ j u, G.c j u ≠ 0 → Grid e u

theorem shift_grid {e f : ℕ} {b : ℚ} {a : ℂ} (h : G.Integral e)
    (hf : e ∣ f) (ha : a = 0 ∨ Grid f b) : (G.shift a b).Integral f := by
  have up : G.Integral f := by
    obtain ⟨l,rfl⟩ := hf
    intro j u hu
    obtain ⟨k,hk⟩ := h j u hu
    refine ⟨l*k,?_⟩
    rw [Nat.cast_mul,Nat.cast_mul,← hk]
    ring
  rcases ha with rfl|⟨k,hk⟩
  · rwa [shift_zero]
  intro j u hu
  change coeffs (move (G.slice b (u+j*b)) a) j ≠ 0 at hu
  obtain ⟨i,hi,ne⟩ := higher_pair hu
  rw [slice_coeff] at ne
  obtain ⟨l,hl⟩ := up i _ ne
  refine ⟨l+(i-j)*k,?_⟩
  rw [Nat.cast_add,Nat.cast_mul,Nat.cast_sub hi,← hl,← hk]
  ring

/-- A bound at every finite Puiseux center. This is a valuation
    condition on the input, independent of any Newton tree. -/
inductive Translate (P : Series) : Series → Prop where
  | refl : Translate P P
  | step {Q : Series} (h : Translate P Q) (a : ℂ) (b : ℚ) (hb : 0 < b) :
      Translate P (Q.shift a b)

def Cap (B : ℕ) := ∀ Q, G.Translate Q → ∃ u : ℚ, u ≤ B ∧ Q.c 0 u ≠ 0

theorem cap_shift {B : ℕ} (h : G.Cap B) (a : ℂ) {b : ℚ} (hb : 0 < b) :
    (G.shift a b).Cap B := by
  intro Q hQ
  apply h
  induction hQ with
  | refl => exact .step .refl a b hb
  | step _ c r hr ih => exact .step ih c r hr

theorem orders {e : ℕ} (he : 0 < e) (hg : G.Integral e) :
    ∃ ν : ℕ → ℚ, ∀ j, (∃ u, G.c j u ≠ 0) →
      G.c j (ν j) ≠ 0 ∧ ∀ u, G.c j u ≠ 0 → ν j ≤ u := by
  classical
  have h : ∀ j, ∃ a, (∃ u, G.c j u ≠ 0) →
      G.c j a ≠ 0 ∧ ∀ u, G.c j u ≠ 0 → a ≤ u := by
    intro j
    by_cases hz : ∃ u, G.c j u ≠ 0
    · let P := fun k : ℕ => ∃ u, G.c j u ≠ 0 ∧ (e:ℚ)*u = k
      have hx : ∃ k, P k := by
        obtain ⟨u,hu⟩ := hz
        obtain ⟨k,hk⟩ := hg j u hu
        exact ⟨k,u,hu,hk⟩
      obtain ⟨a,ha,ka⟩ := Nat.find_spec hx
      refine ⟨a,fun _ => ⟨ha,?_⟩⟩
      intro u hu
      obtain ⟨k,hk⟩ := hg j u hu
      apply le_of_mul_le_mul_left _ (show (0:ℚ) < e by exact_mod_cast he)
      rw [ka,hk]
      exact_mod_cast Nat.find_min' hx (m:=k) ⟨u,hu,hk⟩
    · exact ⟨0,fun hh => (hz hh).elim⟩
  exact Classical.skolem.mp h

/-- Current least nonzero joint index in the first nonempty slice. -/
structure Pivot (m : ℕ) (r A : ℚ) : Prop where
  empty : ∀ u, u < A+m*r → G.slice r u = 0
  first : coeffs (G.slice r (A+m*r)) m ≠ 0
  lower : ∀ j, j < m → coeffs (G.slice r (A+m*r)) j = 0

theorem table {m e B : ℕ} {r A : ℚ} (hp : G.Pivot m r A)
    (he : 0 < e) (hg : G.Integral e) (hc : G.Cap B) :
    ∃ T : Table m e r A, T.ν 0 ≤ B ∧ (∀ j, j ∈ T.I ↔ ∃ u, G.c j u ≠ 0) ∧
      (∀ j ∈ T.I, T.v j = G.c j (T.ν j)) ∧
      ∀ j u, G.c j u ≠ 0 → T.ν j ≤ u := by
  classical
  obtain ⟨ν,hν⟩ := G.orders he hg
  let I := (Finset.range (G.D+1)).filter (fun j => ∃ u, G.c j u ≠ 0)
  have mem : ∀ j, j ∈ I ↔ ∃ u, G.c j u ≠ 0 := by
    intro j
    rw [show I = _ from rfl, Finset.mem_filter]
    refine ⟨fun h => h.2,fun h => ⟨?_,h⟩⟩
    obtain ⟨u,hu⟩ := h
    rw [Finset.mem_range]
    by_contra! hn
    exact hu (G.bound _ _ (by omega))
  have hn : ∀ j ∈ I, G.c j (ν j) ≠ 0 := fun j hj => (hν j ((mem j).mp hj)).1
  have hle : ∀ j u, G.c j u ≠ 0 → ν j ≤ u :=
    fun j u hu => (hν j ⟨u,hu⟩).2 u hu
  have ge : ∀ j ∈ I, A+m*r ≤ ν j+j*r := by
    intro j hj
    by_contra! lt
    have h := G.slice_coeff r (ν j+j*r) j
    rw [hp.empty _ lt,add_sub_cancel_right] at h
    exact hn j hj (by rw [← h]; simp [coeffs])
  have first := hp.first
  rw [G.slice_coeff,add_sub_cancel_right] at first
  have hm := (mem m).mpr ⟨A,first⟩
  have pivot : ν m = A := by linarith [hle m A first,ge m hm]
  have below : ∀ j ∈ I, j < m → A+m*r < ν j+j*r := by
    intro j hj lt
    apply lt_of_le_of_ne (ge j hj)
    intro heq
    have h := hp.lower j lt
    rw [heq,G.slice_coeff,add_sub_cancel_right] at h
    exact hn j hj h
  obtain ⟨u,hu,h0⟩ := hc G .refl
  exact ⟨⟨I,ν,fun j => G.c j (ν j),(mem 0).mpr ⟨u,h0⟩,hm,hn,
    fun j hj => hg _ _ (hn j hj),pivot,below,fun j hj _ => ge j hj⟩,
    (hle _ _ h0).trans hu,mem,fun _ _ => rfl,hle⟩

end Series
end Resolution
namespace Resolution

def common (p : Pair) : ℂ[X] := gcd p.1 p.2
def holes (p : Pair) : Finset ℂ := (common p).roots.toFinset
def weight (p : Pair) (a : ℂ) : ℕ := (common p).rootMultiplicity a
def dimension (p : Pair) : ℕ := max p.1.natDegree p.2.natDegree
def reduced (p : Pair) : Pair := (p.1 / common p, p.2 / common p)

theorem weight_pos {p : Pair} {a : ℂ} (ha : a ∈ holes p) : 0 < weight p a := by
  rw [weight,← count_roots]
  exact Multiset.count_pos.mpr (Multiset.mem_toFinset.mp ha)

theorem weight_sum (p : Pair) : ∑ a ∈ holes p, weight p a = (common p).natDegree := by
  simp only [holes,weight,← count_roots]
  rw [Multiset.toFinset_sum_count_eq, (IsAlgClosed.splits (common p)).natDegree_eq_card_roots]

theorem common_ne {p : Pair} (h : p ≠ 0) : common p ≠ 0 := by
  intro he
  have hl : common p ∣ p.1 := gcd_dvd_left _ _
  have hr : common p ∣ p.2 := gcd_dvd_right _ _
  rw [he,zero_dvd_iff] at hl hr
  exact h (Prod.ext hl hr)

theorem budget {p : Pair} (h : p ≠ 0) :
    dimension (reduced p) + ∑ a ∈ holes p, weight p a = dimension p := by
  have h0 := common_ne h
  have hl : common p * (reduced p).1 = p.1 :=
    EuclideanDomain.mul_div_cancel' h0 (gcd_dvd_left _ _)
  have hr : common p * (reduced p).2 = p.2 :=
    EuclideanDomain.mul_div_cancel' h0 (gcd_dvd_right _ _)
  rw [weight_sum]
  unfold dimension
  have g : ∀ z : ℂ[X], z ≠ 0 → (common p * z).natDegree = (common p).natDegree +
      z.natDegree := fun z hz => natDegree_mul h0 hz
  have n : (reduced p).1 ≠ 0 ∨ (reduced p).2 ≠ 0 := by
    by_contra! hn
    rw [hn.1,mul_zero] at hl
    rw [hn.2,mul_zero] at hr
    exact h (Prod.ext hl.symm hr.symm)
  rw [← hl,← hr]
  by_cases ha : (reduced p).1 = 0
  · simp [ha,g _ (n.resolve_left (not_not.mpr ha)),Nat.add_comm]
  by_cases hb : (reduced p).2 = 0
  · simp [hb,g _ ha,Nat.add_comm]
  rw [g _ ha,g _ hb]
  omega

theorem order_iff {p : Pair} (h : p ≠ 0) (a : ℂ) (n : ℕ) :
    n ≤ weight p a ↔ ∀ j < n, coeffs (move p a) j = 0 := by
  rw [weight,le_rootMultiplicity_iff (common_ne h),common,dvd_gcd_iff,
    X_sub_C_pow_dvd_iff,X_sub_C_pow_dvd_iff,X_pow_dvd_iff,X_pow_dvd_iff]
  constructor
  · rintro ⟨l,r⟩ j hj
    exact Prod.ext (l j hj) (r j hj)
  · intro he
    exact ⟨fun j hj => congrArg Prod.fst (he j hj), fun j hj => congrArg Prod.snd (he j hj)⟩

namespace Series
variable (G : Series)

def Front (b u : ℚ) (p : Pair) : Prop :=
  (∀ w < u, G.slice b w = 0) ∧ G.slice b u = p ∧ p ≠ 0

theorem recenter {b u : ℚ} {p : Pair} (h : G.Front b u p) (a : ℂ) :
    (G.shift a b).Pivot (weight p a) b (u-weight p a*b) := by
  constructor
  · intro v hv
    rw [sub_add_cancel] at hv
    rw [shift_slice,h.1 _ hv]
    simp [move]
  · rw [sub_add_cancel,shift_slice,h.2.1]
    intro hz
    have lo := (order_iff h.2.2 a _).mp (le_refl _)
    have he : weight p a + 1 ≤ weight p a := by
      apply (order_iff h.2.2 a _).mpr
      intro j hj
      rcases (Nat.lt_succ_iff.mp hj).eq_or_lt with eq|lt
      · rwa [eq]
      · exact lo j lt
    omega
  · rw [sub_add_cancel,shift_slice,h.2.1]
    exact (order_iff h.2.2 a _).mp le_rfl

theorem choose_face {m e B : ℕ} {r A : ℚ} (hp : G.Pivot m r A)
    (hm : 0 < m) (he : 0 < e) (hg : G.Integral e) (hc : G.Cap B) (hr : 0 ≤ r) :
    ∃ F : Face m e, r < F.b ∧ A + m*F.b ≤ B ∧
      G.Front F.b (A+m*F.b) (F.left,F.right) := by
  obtain ⟨T,cap,mem,hv,hle⟩ := G.table hp he hg hc
  obtain ⟨F,rb,cost,ge,pair⟩ := next_face T hm hr
  have below : ∀ (j : ℕ) (u : ℚ), u+j*F.b < A+m*F.b → G.c j u = 0 := by
    intro j u lt
    by_contra hn
    have h1 := ge j ((mem j).mpr ⟨u,hn⟩)
    linarith [hle _ _ hn]
  refine ⟨F,rb,cost.trans cap,?_,?_,?_⟩
  · intro w hw
    apply ext_pair
    intro j
    rw [slice_coeff,below j (w-j*F.b) (by linarith)]
    simp [coeffs]
    rfl
  · apply ext_pair
    intro j
    rw [slice_coeff]
    change _ = (F.left.coeff j,F.right.coeff j)
    rw [pair]
    split
    · next h =>
      rw [← h.2,add_sub_cancel_right,hv j h.1]
    · next h =>
      by_contra hn
      have hj := (mem j).mpr ⟨_,hn⟩
      exact h ⟨hj,le_antisymm (by linarith [hle _ _ hn]) (ge j hj)⟩
  · obtain ⟨p,hp',_,h⟩ := F.top
    intro hz
    rcases h with rfl|rfl
    · exact hp' (congrArg Prod.fst hz)
    · exact hp' (congrArg Prod.snd hz)

end Series
end Resolution

namespace Resolution
open Series

/-- One unresolved hole. No finiteness of the resolution is assumed. -/
structure State (d B : ℕ) where
  G : Series
  h : ℕ
  m : ℕ
  e : ℕ
  r : ℚ
  A : ℚ
  credit : Credit d h m e r A
  integral : G.Integral e
  cap : G.Cap B
  pivot : G.Pivot m r A

namespace State
variable {d B : ℕ} (s : State d B)

def startAt (G : Series) (hg : G.Integral 1) (hc : G.Cap B) (hd : 0 < d)
    (hp : G.Pivot d 0 0) : State d B :=
  ⟨G,0,d,1,0,0,start hd,hg,hc,hp⟩

theorem available : ∃ F : Face s.m s.e, s.r < F.b ∧ s.A + s.m*F.b ≤ B ∧
    s.G.Front F.b (s.A+s.m*F.b) (F.left,F.right) :=
  s.G.choose_face s.pivot s.credit.2.1 s.credit.1 s.integral s.cap s.credit.2.2.2.1

def edge : Face s.m s.e := s.available.choose
def p : Pair := (s.edge.left,s.edge.right)
theorem grow : s.r < s.edge.b := s.available.choose_spec.1
theorem upper : s.A + s.m*s.edge.b ≤ B := s.available.choose_spec.2.1
theorem front : s.G.Front s.edge.b (s.A+s.m*s.edge.b) s.p := s.available.choose_spec.2.2
theorem depth : s.h + 1 + d ≤ d*B+1 := depth_bound s.credit s.edge s.grow s.upper

abbrev Child := {a : ℂ // a ∈ holes s.p}

theorem extension (a : s.Child) :
    ∃ f, Charge s.m s.e (weight s.p a) f s.edge.b ∧ s.e ∣ f ∧
      ((a:ℂ) = 0 ∨ Grid f s.edge.b) := by
  have h : (X - C (a:ℂ))^(weight s.p a) ∣ common s.p := pow_rootMultiplicity_dvd _ _
  exact s.edge.branch s.credit.1 a (dvd_trans h (gcd_dvd_left _ _))
    (dvd_trans h (gcd_dvd_right _ _))

def child (a : s.Child) : State d B where
  G := s.G.shift a s.edge.b
  h := s.h+1
  m := weight s.p a
  e := (s.extension a).choose
  r := s.edge.b
  A := s.A+((s.m:ℚ)-weight s.p a)*s.edge.b
  credit := advance s.credit s.edge s.grow (weight_pos a.property) (s.extension a).choose_spec.1
  integral := s.G.shift_grid s.integral (s.extension a).choose_spec.2.1
    (s.extension a).choose_spec.2.2
  cap := s.G.cap_shift s.cap a s.edge.pos
  pivot := by
    rw [show s.A+((s.m:ℚ)-weight s.p a)*s.edge.b =
      s.A+s.m*s.edge.b-weight s.p a*s.edge.b by ring]
    exact s.G.recenter s.front a

def fuel := d*B+1 - (s.h+d)

theorem decreases (a : s.Child) : (s.child a).fuel < s.fuel := by
  have h := s.depth
  unfold fuel
  rw [show (s.child a).h = s.h+1 from rfl]
  omega

def Step (x y : State d B) := ∃ a : y.Child, x = y.child a

theorem terminates : WellFounded (Step (d := d) (B := B)) := by
  apply Subrelation.wf _ (measure (fun x : State d B => x.fuel)).wf
  rintro _ y ⟨a,rfl⟩
  exact y.decreases a

/-- A genuine finite tree with a branch for each distinct common root. -/
inductive Branches (X : Type) (C : X → Type) where
  | node (s : X) (children : C s → Branches X C)

abbrev Tree (d B : ℕ) := Branches (State d B) Child

set_option maxHeartbeats 650000 in
def resolve (s : State d B) : Tree d B :=
  .node s (fun a => resolve (s.child a))
termination_by s.fuel
decreasing_by exact s.decreases _

set_option maxHeartbeats 650000 in
def mass : Tree d B → ℕ
  | .node s f => dimension (reduced s.p) + ∑ a : s.Child, mass (f a)

set_option maxHeartbeats 650000 in
theorem complete (s : State d B) : mass s.resolve = s.m := by
  rw [resolve,mass]
  have each : ∀ a : s.Child, mass (s.child a).resolve = weight s.p a := fun a =>
    complete (s.child a)
  simp_rw [each]
  have eq : (∑ a : s.Child, weight s.p a) = ∑ a ∈ holes s.p, weight s.p a :=
    Finset.sum_attach (holes s.p) (weight s.p)
  rw [eq,budget s.front.2.2]
  exact s.edge.degree
termination_by s.fuel
decreasing_by exact s.decreases _

end State
end Resolution
