import Physical

/- A first jet needs two divisor points to keep resolving past one
   more radius of normalization cost. Count on the minimal center grid. -/
set_option autoImplicit false
noncomputable section
open Resolution Physical Finset
namespace OrbitDepth

/-- Contact data for the f conjugate centers through b. The Gauss estimate
    concerns only the current face, not the later normalization order. -/
structure Contacts (d f : ℕ) (b c : ℚ) (G : Series) where
  N : ℕ
  size : N ≤ d+1
  v : Fin f → Fin N → ℚ
  apart : ∀ i k j, b < v i j → b < v k j → i = k
  gauss : ∀ i, ∑ j, min (v i j) b ≤ c+b
  product : ∀ i, (∀ j, v i j ≤ b) → G.c 0 (∑ j, v i j) ≠ 0
  residue : ∀ i j, b < v i j → (∀ l, l ≠ j → v i l ≤ b) →
    G.c 0 (∑ l ∈ univ.erase j, v i l) ≠ 0

variable {d B e f m n h : ℕ} {b c r A : ℚ} {G : Series} {s t : State d B}

theorem sparse (wide : d+1 < 2*f) (D : Contacts d f b c G) :
    ∃ i, ∀ j k, b < D.v i j → b < D.v i k → j = k := by
  by_contra! hh
  choose p q hp hq hn using hh
  let g : Fin f × Bool → Fin D.N := fun z => if z.2 then p z.1 else q z.1
  have high : ∀ z, b < D.v z.1 (g z) := by
    rintro ⟨i, _|_⟩
    · exact hq i
    · exact hp i
  have inj : Function.Injective g := by
    rintro ⟨i,a⟩ ⟨k,w⟩ heq
    have hi := high (i,a)
    rw [heq] at hi
    have ik : i = k := D.apart _ _ _ hi (high (k,w))
    subst k
    cases a <;> cases w <;> simp_all [g, Ne.symm]
  have count := Fintype.card_le_of_injective g inj
  simp only [Fintype.card_prod,Fintype.card_bool,Fintype.card_fin] at count
  have := D.size
  omega

theorem local_cap (wide : d+1 < 2*f) (hb : 0 < b)
    (D : Contacts d f b c t.G) : cost t ≤ c+b := by
  obtain ⟨i,hi⟩ := sparse wide D
  have cap := D.gauss i
  by_cases low : ∀ j, D.v i j ≤ b
  · refine (cost_le t (D.product i low)).trans (le_trans ?_ cap)
    exact sum_le_sum fun j _ => le_min le_rfl (low j)
  push Not at low
  obtain ⟨j,hj⟩ := low
  have other : ∀ k, k ≠ j → D.v i k ≤ b :=
    fun k hn => le_of_not_gt fun hk => hn (hi k j hk hj)
  refine (cost_le t (D.residue i j hj other)).trans (le_trans ?_ cap)
  rw [← add_sum_erase _ _ (mem_univ j), min_eq_right hj.le]
  exact le_add_of_nonneg_of_le hb.le (sum_le_sum fun k hk =>
    le_min le_rfl (other _ (mem_erase.mp hk).1))

/-- Two grid ticks per increase in the denominator, with k counting
    the occupied positions on the current grid. -/
def Saved (h e : ℕ) (A r : ℚ) : Prop :=
  ∃ k : ℕ, (k:ℚ) ≤ e*r ∧ (h:ℚ)+2*e ≤ e*A+k+2

theorem first_drop {q : ℕ} (hq : 0 < q) (small : 2*q ≤ d+1)
    (cost : q*n ≤ d) : 2*(q-1) ≤ d-n := by
  by_cases one : n ≤ 1
  · omega
  have lo : (q-1)*2 ≤ (q-1)*n := Nat.mul_le_mul_left _ (by omega)
  rw [Nat.sub_mul q 1 n,Nat.one_mul] at lo
  omega

theorem drop {q : ℕ} (hq : 0 < q) (hn : 0 < n) (cost : q*n ≤ m)
    (init : h = 0 → 2*q ≤ m+1) :
    2*((q:ℚ)-1) ≤ ((q:ℚ)-1)*h+((m:ℚ)-n) := by
  have nm : n ≤ m := (Nat.le_mul_of_pos_left n hq).trans cost
  have q1 : 1 ≤ q := hq
  by_cases hz : h = 0
  · have bound := first_drop hq (init hz) cost
    have eq : 2*(↑(q-1):ℚ) ≤ ↑(m-n) := by exact_mod_cast bound
    rw [Nat.cast_sub q1,Nat.cast_sub nm,Nat.cast_one] at eq
    simpa [hz] using eq
  have lo : (q-1)*1 ≤ (q-1)*n := Nat.mul_le_mul_left _ hn
  rw [Nat.mul_one,Nat.sub_mul,Nat.one_mul] at lo
  have ge : (q:ℚ) ≤ (m:ℚ)-n+1 := by
    have u : q+n ≤ m+1 := by omega
    have u' : (q:ℚ)+n ≤ m+1 := by exact_mod_cast u
    linarith
  have q' : 1 ≤ (q:ℚ) := by exact_mod_cast q1
  have h' : 1 ≤ (h:ℚ) := by exact_mod_cast (show 1 ≤ h by omega)
  linarith [mul_le_mul_of_nonneg_left h' (sub_nonneg.mpr q')]

theorem save_step (old : Saved h e A r) (he : 0 < e)
    (init : h = 0 → e = 1 ∧ m = d) (grow : r < b)
    (hn : 0 < n) (chg : Charge m e n f b) (dv : e ∣ f) (small : 2*f ≤ d+1) :
    Saved (h+1) f (A+((m:ℚ)-n)*b) b := by
  obtain ⟨k,hk,inv⟩ := old
  obtain ⟨ef,fn,pay⟩ := chg
  have kb := hk.trans_lt (mul_lt_mul_of_pos_left grow (by positivity))
  rcases pay with grid|⟨rfl,hz⟩
  · obtain ⟨q,rfl⟩ := dv
    have hq : 0 < q := Nat.pos_of_mul_pos_left (he.trans_le ef)
    have cm : q*n ≤ m := Nat.le_of_mul_le_mul_left (by rwa [← Nat.mul_assoc]) he
    have nm : n ≤ m := (Nat.le_mul_of_pos_left n hq).trans cm
    have fee := drop hq hn cm (h:=h) (fun hz => by
      obtain ⟨eq,me⟩ := init hz
      rwa [eq,Nat.one_mul,← me] at small)
    have kk : (↑(q*k):ℚ) < ↑(e*q)*b := by
      push_cast
      linarith [mul_lt_mul_of_pos_left kb (by positivity : (0:ℚ) < q)]
    have tick := grid_tick grid kk
    have one : 1 ≤ (↑(e*q):ℚ)*b := by linarith [Nat.cast_nonneg (α:=ℚ) (q*k)]
    have paid := mul_le_mul_of_nonneg_right one
      (sub_nonneg.mpr (by exact_mod_cast nm : (n:ℚ) ≤ m))
    refine ⟨q*k+1,by simpa only [Nat.cast_add,Nat.cast_one] using tick,?_⟩
    push_cast at paid ⊢
    linarith [mul_le_mul_of_nonneg_left inv (Nat.cast_nonneg (α:=ℚ) q)]
  · refine ⟨k,kb.le,?_⟩
    push_cast
    linarith

theorem simple_grid (me : s.m = 1) (hg : s.G.Integral e) : Grid e s.edge.b := by
  obtain ⟨q,hq,gr,le,_⟩ := (regrid s hg).mesh
  have eq : q = 1 := by omega
  rw [eq,Nat.mul_one] at gr
  exact gr

/-- The remainder of a branch of weight one costs at least one grid
    position per edge, including its terminal edge. -/
theorem simple_tail (path : Reach s t) (he : 0 < e) (hg : s.G.Integral e)
    (me : s.m = 1) {k : ℕ} (hk : (k:ℚ) ≤ e*s.r) :
    (t.h:ℚ)+1+k+e*s.A ≤ s.h+e*cost t := by
  induction path generalizing k with
  | @here s =>
    have tick := grid_tick (simple_grid me hg)
      (hk.trans_lt (mul_lt_mul_of_pos_left s.grow (by positivity)))
    unfold cost
    rw [show (s.m:ℚ) = 1 by exact_mod_cast me]
    linarith
  | @next s t a tail ih =>
    have grid := simple_grid me hg
    have tick := grid_tick grid (hk.trans_lt (mul_lt_mul_of_pos_left s.grow (by positivity)))
    obtain ⟨f,_,ef,fn,_⟩ := least_step s he hg a
    have le := Nat.le_of_mul_le_mul_left
      ((Nat.mul_le_mul_right (s.child a).m ef).trans fn) he
    have hn := (s.child a).credit.2.1
    have ne : (s.child a).m = 1 := by omega
    have next := ih (s.G.shift_grid hg (dvd_refl _) (.inr grid)) ne
      (k:=k+1) (by push_cast; exact tick)
    have eq : (s.child a).A = s.A := by
      change s.A+((s.m:ℚ)-(s.child a).m)*s.edge.b = s.A
      rw [show (s.m:ℚ) = 1 by exact_mod_cast me, show ((s.child a).m:ℚ) = 1 by exact_mod_cast ne]
      ring
    rw [eq,show (s.child a).h = s.h+1 from rfl] at next
    push_cast at next
    linarith
theorem finish (he : 0 < e) (hg : s.G.Integral e) (old : Saved s.h e s.A s.r) :
    s.h+1+2*e ≤ e*B+2 := by
  obtain ⟨k,hk,inv⟩ := old
  obtain ⟨q,hq,gr,le,_⟩ := (regrid s hg).mesh
  have eq := Nat.le_mul_of_pos_right e hq
  have tick := grid_tick gr ((hk.trans_lt (mul_lt_mul_of_pos_left s.grow
    (by positivity))).trans_le (mul_le_mul_of_nonneg_right
      (by exact_mod_cast eq : (e:ℚ) ≤ ↑(e*q)) s.edge.pos.le))
  have cap : (k:ℚ)+1 ≤ (e:ℚ)*s.m*s.edge.b := by
    rw [Nat.cast_mul] at tick
    exact tick.trans (mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_left (by exact_mod_cast le) (by positivity)) s.edge.pos.le)
  have h : (s.h:ℚ)+1+2*e ≤ (e:ℚ)*B+2 := by
    linarith [mul_le_mul_of_nonneg_left s.upper (by positivity : (0:ℚ) ≤ e)]
  exact_mod_cast h

/-- The first denominator larger than half the divisor budget is too
    expensive to improve the bound on its parent grid. -/
theorem wide_finish (he : 0 < e) (old : Saved s.h e s.A s.r) (a : s.Child)
    (path : Reach (s.child a) t) (hg : s.G.Integral e) (least : Least e f a s.edge.b)
    (cap : e*s.m ≤ d) (small : 2*e ≤ d+1)
    (pay : Charge s.m e (s.child a).m f s.edge.b) (wide : d+1 < 2*f)
    (D : Contacts d f s.edge.b (cost s) t.G) : t.h+1+2*e ≤ e*B+2 := by
  obtain ⟨k,hk,inv⟩ := old
  obtain ⟨ef,fn,payment⟩ := pay
  have ne : (s.child a).m = 1 := by
    have pn := (s.child a).credit.2.1
    by_contra! hne
    have big := Nat.mul_le_mul_left f (show 2 ≤ (s.child a).m by omega)
    omega
  rw [ne,Nat.mul_one] at fn
  have grid : Grid f s.edge.b := by
    rcases payment with g|⟨fe,_⟩
    · exact g
    · omega
  obtain ⟨j,hj⟩ := grid
  have remain := simple_tail path least.1 (s.G.shift_grid hg least.2.1 least.2.2.1) ne
    (k:=j) hj.ge
  have eq : (s.child a).A = cost s-s.edge.b := by
    change s.A+((s.m:ℚ)-(s.child a).m)*s.edge.b = s.A+s.m*s.edge.b-s.edge.b
    rw [show ((s.child a).m:ℚ) = 1 by exact_mod_cast ne]
    ring
  rw [eq,show (s.child a).h = s.h+1 from rfl,← hj] at remain
  push_cast at remain
  have du := local_cap wide s.edge.pos D
  have fee := mul_le_mul_of_nonneg_left (show cost t-cost s ≤ s.edge.b by linarith)
    (sub_nonneg.mpr (by exact_mod_cast ef : (e:ℚ) ≤ f))
  have load := mul_le_mul_of_nonneg_right (by exact_mod_cast fn : (f:ℚ) ≤ e*s.m) s.edge.pos.le
  have before := hk.trans_lt (mul_lt_mul_of_pos_left s.grow (by positivity))
  have last := mul_le_mul_of_nonneg_left (show cost t ≤ B from t.upper)
    (Nat.cast_nonneg (α:=ℚ) e)
  have hh : (t.h:ℚ)+1+2*e < (e:ℚ)*B+2+1 := by
    unfold cost at fee remain last
    linarith
  have end' : t.h+1+2*e < e*B+2+1 := by exact_mod_cast hh
  omega
/-- Input on wide transitions only. The analytic ingredients are the
    denominator product, logarithmic-derivative residues and Gauss bound. -/
def Supported (root : State d B) : Prop :=
  ∀ (s t : State d B) (e f : ℕ), History root s e → 2*e ≤ d+1 → d+1 < 2*f →
    ∀ a : s.Child, Least e f a s.edge.b → Reach (s.child a) t →
    Nonempty (Contacts d f s.edge.b (cost s) t.G)

theorem effective_grid {root : State d B} (sup : Supported root)
    (path : Reach s t) (pre : History root s e) (he : 0 < e) (hg : s.G.Integral e)
    (small : 2*e ≤ d+1) (cap : e*s.m ≤ d) (init : s.h = 0 → e = 1 ∧ s.m = d)
    (old : Saved s.h e s.A s.r) :
    ∃ g : ℕ, 0 < g ∧ 2*g ≤ d+1 ∧ t.h+1+2*g ≤ g*B+2 := by
  induction path generalizing e with
  | here => exact ⟨e,he,small,finish he hg old⟩
  | @next s t a tail ih =>
    obtain ⟨f,least,pay⟩ := least_step s he hg a
    rcases le_or_gt (2*f) (d+1) with ok|wide
    · have book := save_step old he init s.grow (s.child a).credit.2.1 pay least.2.1 ok
      exact ih (.next pre a least) least.1 (s.G.shift_grid hg least.2.1 least.2.2.1)
        ok (pay.2.1.trans cap) (by change s.h+1 = 0 → _; omega) book
    · exact ⟨e,he,small,wide_finish he old a tail hg least cap small pay wide
        (sup s t e f pre small wide a least tail).some⟩

/-- H ≤ 2 + floor((d+1)/2) * (B-2) for integral B ≥ 2. -/
theorem half_depth (hd : 1 ≤ d)
    (hg : G.Integral 1) (hc : G.Cap B) (hp : G.Pivot d 0 0)
    (sup : Supported (State.startAt G hg hc hd hp))
    (path : Reach (State.startAt G hg hc hd hp) t) :
    t.h+1 ≤ 2 + (d+1)/2 * (B-2) := by
  have old : Saved 0 1 0 0 := ⟨0,by norm_num,by norm_num⟩
  obtain ⟨g,_,size,bound⟩ := effective_grid sup path .start (by decide) hg (by omega)
    (by change 1*d ≤ d; simp) (fun _ => ⟨rfl,rfl⟩) old
  have mul := Nat.mul_le_mul_right (B-2) (show g ≤ (d+1)/2 by omega)
  rw [Nat.mul_sub] at mul
  omega

/-- No equality in the 05 estimate beyond the trivial one-edge case. -/
theorem strict_depth (hd : 3 ≤ d) (hb : 2 ≤ B)
    (hg : G.Integral 1) (hc : G.Cap B) (hp : G.Pivot d 0 0)
    (sup : Supported (State.startAt G hg hc (by omega) hp))
    (path : Reach (State.startAt G hg hc (by omega) hp) t) :
    t.h+1 < 1+(d-1)*(B-1) := by
  have half := half_depth (by omega : 1 ≤ d) hg hc hp sup path
  have mul := Nat.mul_le_mul_right (B-2) (show (d+1)/2 ≤ d-1 by omega)
  rw [show B-1 = B-2+1 by omega,Nat.mul_add,Nat.mul_one]
  omega

end OrbitDepth
