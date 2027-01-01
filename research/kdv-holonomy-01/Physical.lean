import Descent

/- Depth of a finite logarithmic-derivative hole. Denominator labels are
   separate from State.e, which may use a nonminimal lattice. -/
set_option autoImplicit false
noncomputable section
open Resolution Finset
namespace Physical

/-- Contacts with the local divisor for the d conjugates of a translated
    center. Exact coincidences may be recorded by any value above b.
    The two witnesses are the product and unique-residue valuation rules. -/
structure Divisor (d : ℕ) (b : ℚ) (G : Series) where
  N : ℕ
  size : N ≤ d+1
  v : Fin d → Fin N → ℚ
  apart : ∀ i k j, b < v i j → b < v k j → i = k
  product : ∀ i, (∀ j, v i j ≤ b) →
    ∃ u, u = ∑ j, v i j ∧ G.c 0 u ≠ 0
  residue : ∀ i j, b < v i j → (∀ l, l ≠ j → v i l ≤ b) →
    ∃ u, u = ∑ l ∈ univ.erase j, v i l ∧ G.c 0 u ≠ 0

variable {d B : ℕ} {b : ℚ} {G : Series}

theorem sparse_disk (hd : 1 < d) (D : Divisor d b G) :
    ∃ i, ∀ j k, b < D.v i j → b < D.v i k → j = k := by
  by_contra! h
  choose p q hp hq hn using h
  let g : Fin d × Bool → Fin D.N := fun z => if z.2 then p z.1 else q z.1
  have high : ∀ z, b < D.v z.1 (g z) := by
    rintro ⟨i, _|_⟩
    · exact hq i
    · exact hp i
  have inj : Function.Injective g := by
    rintro ⟨i,c⟩ ⟨k,a⟩ he
    have hi := high (i,c)
    rw [he] at hi
    have ik : i = k := D.apart _ _ _ hi (high (k,a))
    subst k
    cases c <;> cases a <;> simp_all [g, Ne.symm]
  have count := Fintype.card_le_of_injective g inj
  simp only [Fintype.card_prod,Fintype.card_bool,Fintype.card_fin] at count
  have := D.size
  omega

theorem contact_cap (hd : 1 < d) (hb : 0 < b) (D : Divisor d b G) :
    ∃ u, u ≤ ((d:ℚ)+1)*b ∧ G.c 0 u ≠ 0 := by
  have bound : ∀ (i : Fin d) (S : Finset (Fin D.N)), (∀ j ∈ S, D.v i j ≤ b) →
      ∑ j ∈ S, D.v i j ≤ ((d:ℚ)+1)*b := by
    intro i S hv
    have c : S.card ≤ d+1 := (card_le_univ S).trans (by simpa using D.size)
    calc
      _ ≤ ∑ _j ∈ S, b := sum_le_sum hv
      _ = (S.card:ℚ)*b := by rw [sum_const,nsmul_eq_mul]
      _ ≤ _ := mul_le_mul_of_nonneg_right (by exact_mod_cast c) hb.le
  obtain ⟨i,hi⟩ := sparse_disk hd D
  by_cases h : ∀ j, D.v i j ≤ b
  · obtain ⟨_,rfl,hu⟩ := D.product i h
    exact ⟨_,bound i _ (fun j _ => h j),hu⟩
  push Not at h
  obtain ⟨j,hj⟩ := h
  have low : ∀ k, k ≠ j → D.v i k ≤ b :=
    fun k hn => le_of_not_gt fun hk => hn (hi k j hk hj)
  obtain ⟨_,rfl,hu⟩ := D.residue i j hj low
  exact ⟨_,bound i _ (fun k hk => low k (mem_erase.mp hk).1),hu⟩

def cost (t : State d B) : ℚ := t.A+t.m*t.edge.b

theorem cost_le (t : State d B) {u : ℚ} (hu : t.G.c 0 u ≠ 0) : cost t ≤ u := by
  by_contra! h
  have he := t.G.slice_coeff t.edge.b u 0
  rw [t.front.1 _ h] at he
  simp [coeffs] at he
  exact hu he.symm

/-- Each step is an actual child in the 04 tree. Use the true denominator
    of the Puiseux center. Divisor data are only used when it first hits d. -/
inductive Route : State d B → ℕ → State d B → Prop where
  | stop {s : State d B} {e : ℕ} (mesh : s.m = 1 → Grid e s.edge.b) : Route s e s
  | step {s t : State d B} {e f : ℕ} (a : s.Child)
      (pay : Charge s.m e (s.child a).m f s.edge.b)
      (orbit : e < d → f = d → Nonempty (Divisor d s.edge.b t.G))
      (tail : Route (s.child a) f t) : Route s e t

def allowance (m : ℕ) : ℚ := if m = 1 then 1 else 0

def Track (d h m e : ℕ) (r A u : ℚ) : Prop :=
  0 < e ∧ e*m ≤ d ∧ 0 ≤ A ∧ ∃ k : ℕ, (k:ℚ) ≤ e*r ∧
    (if e = d then (h:ℚ)+d < d*A+k+3-u
     else (h:ℚ)+d ≤ ((d:ℚ)-1)*A+m+k+allowance m)

theorem grid_tick {e k : ℕ} (g : Grid e b) (lt : (k:ℚ) < e*b) : (k:ℚ)+1 ≤ e*b := by
  obtain ⟨j,hj⟩ := g
  rw [hj] at lt ⊢
  exact_mod_cast (show k+1 ≤ j by exact_mod_cast (show k < j by exact_mod_cast lt))

theorem step_cost {m n e : ℕ} (hd : 1 < d) (he : 0 < e) (cap : e*m ≤ d)
    (hn : 0 < n) (nm : n ≤ m) (hb : 0 < b)
    (hz : 1 ≤ (e:ℚ)*(m-n:ℚ)*b) :
    (m:ℚ)+allowance m+1 ≤ ((d:ℚ)-1)*(m-n:ℚ)*b+n+allowance n := by
  have lt : n < m := by
    by_contra! h
    have eq := le_antisymm nm h
    rw [eq,sub_self,mul_zero,zero_mul] at hz
    norm_num at hz
  have cm : e*(m-1) ≤ d-1 := by
    rw [Nat.mul_sub,Nat.mul_one]
    omega
  have cm' : (e:ℚ)*((m:ℚ)-1) ≤ (d:ℚ)-1 := by
    have h : (e:ℚ)*↑(m-1) ≤ ↑(d-1) := by exact_mod_cast cm
    rw [Nat.cast_sub (by omega : 1 ≤ m),Nat.cast_sub (by omega : 1 ≤ d),Nat.cast_one] at h
    exact h
  have m1 : 1 ≤ (m:ℚ) := by exact_mod_cast (show 1 ≤ m by omega)
  have ge := mul_le_mul_of_nonneg_left hz (sub_nonneg.mpr m1)
  have le := mul_le_mul_of_nonneg_right cm'
    (mul_nonneg (sub_nonneg.mpr (show (n:ℚ) ≤ m by exact_mod_cast nm)) hb.le)
  rw [allowance,ite_eq_right (by omega : m ≠ 1),allowance]
  split
  · next eq => subst n; push_cast at *; linarith
  · next ne =>
      have : 2 ≤ (n:ℚ) := by exact_mod_cast (show 2 ≤ n by omega)
      linarith
theorem move_track {h m n e f : ℕ} {r A u : ℚ}
    (hd : 1 < d) (old : Track d h m e r A u) (hb : 0 < b) (grow : r < b)
    (unit : 1 ≤ (d:ℚ)*b) (hn : 0 < n) (chg : Charge m e n f b)
    (full : e < d → f = d → u ≤ ((d:ℚ)+1)*b) :
    Track d (h+1) n f b (A+((m:ℚ)-n)*b) u := by
  obtain ⟨he,cap,ha,k,hk,inv⟩ := old
  obtain ⟨ef,fn,pay⟩ := chg
  have nm := Nat.le_of_mul_le_mul_left ((Nat.mul_le_mul_right n ef).trans fn) he
  have nm' : (n:ℚ) ≤ m := by exact_mod_cast nm
  have fp := he.trans_le ef
  have fd := (Nat.le_mul_of_pos_right f hn).trans (fn.trans cap)
  have ed := ef.trans fd
  have kb := hk.trans_lt (mul_lt_mul_of_pos_left grow (by positivity))
  have kf := kb.trans_le (mul_le_mul_of_nonneg_right (by exact_mod_cast ef : (e:ℚ) ≤ f) hb.le)
  refine ⟨fp,fn.trans cap,add_nonneg ha (mul_nonneg (sub_nonneg.mpr nm') hb.le),?_⟩
  by_cases eq : f = d
  · subst f
    have g : Grid d b := by
      rcases pay with hg|⟨de,hz⟩
      · exact hg
      · subst e
        have lm := Nat.le_of_mul_le_mul_left (show d*m ≤ d*1 by simpa using cap) he
        have eq : n = m := by omega
        rw [eq,sub_self,mul_zero,zero_mul] at hz
        norm_num at hz
    have n1 := Nat.le_of_mul_le_mul_left (show d*n ≤ d*1 by simpa using fn.trans cap) fp
    have en : n = 1 := by omega
    subst n
    obtain ⟨j,hj⟩ := g
    refine ⟨j,hj.ge,?_⟩
    rw [ite_eq_left rfl,← hj]
    push_cast
    rcases ed.eq_or_lt with rfl|lt
    · rw [ite_eq_left rfl] at inv
      have m1 := Nat.le_of_mul_le_mul_left (show e*m ≤ e*1 by simpa using cap) he
      have me : m = 1 := by omega
      rw [me,Nat.cast_one]
      linarith [grid_tick ⟨j,hj⟩ kb]
    · have me : 2 ≤ m := by
        by_contra! small
        have me : m = 1 := by omega
        rw [me,Nat.mul_one,Nat.mul_one] at fn
        omega
      rw [ite_eq_right lt.ne,allowance,ite_eq_right (by omega : m ≠ 1)] at inv
      have m2 : 2 ≤ (m:ℚ) := by exact_mod_cast me
      have e1 : (e:ℚ)+1 ≤ d := by exact_mod_cast lt
      have aux := mul_le_mul_of_nonneg_left unit (sub_nonneg.mpr m2)
      have aux' := mul_le_mul_of_nonneg_right e1 hb.le
      linarith [full lt rfl]
  have fl := lt_of_le_of_ne fd eq
  rw [ite_eq_right (ef.trans_lt fl).ne] at inv
  rcases pay with hg|⟨_,hz⟩
  · refine ⟨k+1, by push_cast; exact grid_tick hg kf, ?_⟩
    rw [ite_eq_right eq]
    have f1 : (f:ℚ)+1 ≤ d := by exact_mod_cast fl
    have lb : 1 ≤ ((d:ℚ)-1)*b := by
      linarith [grid_tick hg kf, Nat.cast_nonneg (α := ℚ) k,
        mul_le_mul_of_nonneg_right f1 hb.le]
    have al : allowance m ≤ allowance n := by
      unfold allowance
      split_ifs <;> norm_num; omega
    push_cast
    linarith [mul_le_mul_of_nonneg_right lb (sub_nonneg.mpr nm')]
  · refine ⟨k,kf.le,?_⟩
    rw [ite_eq_right eq]
    push_cast
    linarith [step_cost hd he cap hn nm hb hz]

theorem unit_cost (s : State d B) : 1 ≤ (d:ℚ)*s.edge.b :=
  (s.edge.unit s.credit.1).trans (mul_le_mul_of_nonneg_right
    (by exact_mod_cast s.credit.2.2.1) s.edge.pos.le)

theorem finish {s : State d B} {e : ℕ} (hd : 1 < d)
    (stop : s.m = 1 → Grid e s.edge.b) (inv : Track d s.h s.m e s.r s.A (cost s)) :
    s.h+1+d ≤ (d-1)*B+2 := by
  obtain ⟨he,cap,ha,k,hk,h⟩ := inv
  have hm := s.credit.2.1
  have kb := hk.trans_lt (mul_lt_mul_of_pos_left s.grow (by positivity))
  have ed := (Nat.le_mul_of_pos_right e hm).trans cap
  have d1 : 1 ≤ (d:ℚ) := by exact_mod_cast (show 1 ≤ d by omega)
  have up := mul_le_mul_of_nonneg_left s.upper (sub_nonneg.mpr d1)
  suffices hh : (s.h:ℚ)+1+d < ((d:ℚ)-1)*B+2+1 by
    have hn : s.h+1+d < (d-1)*B+2+1 := by
      have he : (s.h:ℚ)+1+d < (↑(d-1):ℚ)*B+2+1 := by
        rw [Nat.cast_sub (by omega : 1 ≤ d),Nat.cast_one]
        exact hh
      exact_mod_cast he
    omega
  rcases ed.eq_or_lt with eq|lt
  · subst e
    rw [ite_eq_left rfl,cost] at h
    have le := Nat.le_of_mul_le_mul_left (show d*s.m ≤ d*1 by simpa using cap) he
    have me : s.m = 1 := by omega
    have tick := grid_tick (stop me) kb
    rw [show (s.m:ℚ) = 1 by exact_mod_cast me] at up h
    linarith
  rw [ite_eq_right lt.ne,allowance] at h
  have e1 : (e:ℚ)+1 ≤ d := by exact_mod_cast lt
  by_cases me : s.m = 1
  · rw [ite_eq_left me,me] at h
    rw [show (s.m:ℚ) = 1 by exact_mod_cast me] at up
    push_cast at h
    linarith [grid_tick (stop me) kb,mul_le_mul_of_nonneg_right e1 s.edge.pos.le]
  rw [ite_eq_right me] at h
  have m2 : 2 ≤ (s.m:ℚ) := by exact_mod_cast (show 2 ≤ s.m by omega)
  have md : (s.m:ℚ) ≤ d := by exact_mod_cast (Nat.le_mul_of_pos_left s.m he).trans cap
  linarith [s.edge.pos, mul_le_mul_of_nonneg_left (unit_cost s) (sub_nonneg.mpr m2),
    mul_le_mul_of_nonneg_right e1 s.edge.pos.le, mul_le_mul_of_nonneg_right md s.edge.pos.le]

theorem route_bound {s t : State d B} {e : ℕ} (hd : 1 < d) (R : Route s e t)
    (start : Track d s.h s.m e s.r s.A (cost t)) :
    t.h+1+d ≤ (d-1)*B+2 := by
  induction R with
  | stop mesh => exact finish hd mesh start
  | @step s t e f a pay orbit tail ih =>
    apply ih
    apply move_track hd start s.edge.pos s.grow (unit_cost s) (s.child a).credit.2.1 pay
    intro lt eq
    obtain ⟨u,hu,hc⟩ := contact_cap hd s.edge.pos (orbit lt eq).some
    exact (cost_le t hc).trans hu

/-- In a multiple hole of a first jet, H ≤ 1 + (d-1)(B-1). -/
theorem jet_depth (hd : 1 < d) (hg : G.Integral 1) (hc : G.Cap B)
    (hp : G.Pivot d 0 0) {t : State d B}
    (R : Route (State.startAt G hg hc (by omega) hp) 1 t) :
    t.h+1+d ≤ (d-1)*B+2 := by
  apply route_bound hd R
  change Track d 0 d 1 0 0 (cost t)
  refine ⟨by decide,by simp,le_rfl,0,by simp,?_⟩
  simp [hd.ne,allowance,hd.ne']

end Physical
namespace Physical
open Polynomial

variable {d B : ℕ} {s t : State d B} {e : ℕ}

/-- Recover the lattice of the same edge from any integral presentation. -/
def regrid (s : State d B) (hg : s.G.Integral e) : Face s.m e where
  b := s.edge.b
  pos := s.edge.pos
  left := s.edge.left
  right := s.edge.right
  degree := s.edge.degree
  tie := s.edge.tie
  lattice := by
    intro j hj
    have le : j ≤ s.m := by
      rw [← s.edge.degree]
      rcases hj with l|r
      · exact le_max_of_le_left (le_natDegree_of_ne_zero l)
      · exact le_max_of_le_right (le_natDegree_of_ne_zero r)
    have pivot := s.pivot.first
    rw [Series.slice_coeff,add_sub_cancel_right] at pivot
    obtain ⟨k,hk⟩ := hg _ _ pivot
    have live : Resolution.coeffs s.p j ≠ 0 := fun hz =>
      hj.elim (fun l => l (congrArg Prod.fst hz)) (fun r => r (congrArg Prod.snd hz))
    rw [← s.front.2.1,Series.slice_coeff] at live
    obtain ⟨l,hl⟩ := hg _ _ live
    have kl : k ≤ l := by
      have le' : (j:ℚ) ≤ s.m := by exact_mod_cast le
      have h : (k:ℚ) ≤ l := by
        rw [← hk,← hl]
        exact mul_le_mul_of_nonneg_left (by linarith [mul_le_mul_of_nonneg_right le' s.edge.pos.le]) (by positivity)
      exact_mod_cast h
    refine ⟨l-k,?_⟩
    rw [Nat.cast_sub kl,← hl,← hk]
    ring

/-- The smallest multiple of the previous denominator clearing the
    new, nonzero center term. A zero term never enlarges the lattice. -/
def Least (e f : ℕ) (a : ℂ) (b : ℚ) : Prop :=
  0 < f ∧ e ∣ f ∧ (a = 0 ∨ Grid f b) ∧
    ∀ u : ℕ, 0 < u → e ∣ u → (a = 0 ∨ Grid u b) → f ≤ u

set_option maxHeartbeats 800000 in
theorem least_step (s : State d B) (he : 0 < e) (hg : s.G.Integral e) (a : s.Child) :
    ∃ f, Least e f a s.edge.b ∧ Charge s.m e (s.child a).m f s.edge.b := by
  classical
  let F := regrid s hg
  let n := (s.child a).m
  have h : (X-C (a:ℂ))^n ∣ common s.p := pow_rootMultiplicity_dvd _ _
  have hl : (X-C (a:ℂ))^n ∣ F.left := dvd_trans h (gcd_dvd_left _ _)
  have hr : (X-C (a:ℂ))^n ∣ F.right := dvd_trans h (gcd_dvd_right _ _)
  obtain ⟨g,⟨eg,gn,_⟩,dg,ag⟩ := F.branch he a hl hr
  have ex : ∃ f : ℕ, 0 < f ∧ e ∣ f ∧ ((a:ℂ) = 0 ∨ Grid f F.b) := ⟨g,he.trans_le eg,dg,ag⟩
  let f := Nat.find ex
  obtain ⟨hf,df,af⟩ := Nat.find_spec ex
  have fg : f ≤ g := Nat.find_min' ex ⟨he.trans_le eg,dg,ag⟩
  refine ⟨f,⟨hf,df,af,fun u hu du au => Nat.find_min' ex ⟨hu,du,au⟩⟩,
    Nat.le_of_dvd hf df,(Nat.mul_le_mul_right n fg).trans gn,?_⟩
  rcases af with ha|grid
  · have fe : f = e := le_antisymm (Nat.find_min' ex ⟨he,dvd_refl _,.inl ha⟩)
      (Nat.le_of_dvd hf df)
    refine .inr ⟨fe,?_⟩
    obtain ⟨j,hj,hc⟩ := F.tie
    rw [ha,map_zero,sub_zero] at hl hr
    have nj : n ≤ j := by
      by_contra! lt
      exact hc.elim (fun l => l (X_pow_dvd_iff.mp hl _ lt))
        (fun r => r (X_pow_dvd_iff.mp hr _ lt))
    obtain ⟨k,hk⟩ := F.lattice j hc
    have mj : (j:ℚ) < s.m := by exact_mod_cast hj
    have pos : 0 < (k:ℚ) := by
      rw [← hk]
      exact mul_pos (by positivity) (mul_pos (sub_pos.mpr mj) F.pos)
    have kp : 0 < k := by exact_mod_cast pos
    have one : 1 ≤ (k:ℚ) := by exact_mod_cast kp
    rw [← hk,← mul_assoc] at one
    exact one.trans (mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left
      (sub_le_sub_left (by exact_mod_cast nj : (n:ℚ) ≤ j) _) (by positivity)) F.pos.le)
  · exact .inl grid

inductive Reach : State d B → State d B → Prop where
  | here {s : State d B} : Reach s s
  | next {s t : State d B} (a : s.Child) (tail : Reach (s.child a) t) : Reach s t

inductive History (root : State d B) : State d B → ℕ → Prop where
  | start : History root root 1
  | next {s : State d B} {e f : ℕ} (pre : History root s e) (a : s.Child)
      (least : Least e f a s.edge.b) : History root (s.child a) f

/-- Local analytic input, independent of the number of edges or of B.
    Test the divisor only at the first full-denominator transition. -/
def HasDivisor (root : State d B) : Prop :=
  ∀ (s t : State d B) (e : ℕ), History root s e → e < d →
    ∀ a : s.Child, Least e d a s.edge.b → Reach (s.child a) t →
    Nonempty (Divisor d s.edge.b t.G)

theorem certify {root : State d B} (support : HasDivisor root) (path : Reach s t)
    (pre : History root s e) (he : 0 < e) (hg : s.G.Integral e) : Route s e t := by
  induction path generalizing e with
  | @here s =>
    apply Route.stop
    intro me
    obtain ⟨q,hq,gr,le,_⟩ := (regrid s hg).mesh
    have eq : q = 1 := by omega
    rw [eq,Nat.mul_one] at gr
    exact gr
  | @next s t a tail ih =>
    obtain ⟨f,hf,pay⟩ := least_step s he hg a
    refine Route.step a pay ?_ (ih (.next pre a hf) hf.1
      (s.G.shift_grid hg hf.2.1 hf.2.2.1))
    rintro lt rfl
    exact support s t e pre lt a hf tail

theorem all_paths {G : Series} (hd : 1 < d) (hg : G.Integral 1) (hc : G.Cap B)
    (hp : G.Pivot d 0 0)
    (support : HasDivisor (State.startAt G hg hc (by omega) hp))
    (path : Reach (State.startAt G hg hc (by omega) hp) t) :
    t.h+1+d ≤ (d-1)*B+2 :=
  jet_depth hd hg hc hp (certify support path .start (by decide) hg)

end Physical
