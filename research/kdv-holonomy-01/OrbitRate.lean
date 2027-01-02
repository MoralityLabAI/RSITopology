import FixedGap

/- A large orbit with no repeated sign has a short tail after its
   first simple child.  The incoming weight may now be three. -/
set_option autoImplicit false
noncomputable section
open Resolution Physical OrbitDepth FixedGap
namespace OrbitRate

variable {d B e f k R : ℕ} {s t root : State d B} {b : ℚ}

/-- Sum and sum of squares of three indicial exponents. -/
theorem indicial_three (a n l j : ℤ)
    (trace : a-n+l+j = 3) (sq : (a-n)^2+l^2+j^2 = 6*n+5) :
    (a-n)^2 ≤ 2*(a+n) := by
  have h := sq_nonneg (l-j)
  have eq := congrArg (fun v : ℤ => v^2) (show l+j = 3-(a-n) by omega)
  by_contra! bad
  have lo : 2*(a+n)+1 ≤ (a-n)^2 := by omega
  linarith

theorem indicial_two (a n : ℤ) (eq : (a-n)*(a-n-1) = 2*n) :
    (a-n)^2 = a+n := by linarith

/-- An orbit over p leading locations, with at least two same-sign
    points in each of f disks. -/
theorem location_bound (a n p c : ℕ) (num : 2*f ≤ p*a)
    (mass : p*(a+n) ≤ d+1) (gap : ((a:ℤ)-n)^2 ≤ c*(a+n))
    (big : d+1 < 4*f) :
    (4*f-(d+1))^2 ≤ p*c*(d+1) := by
  have h : 2*(f:ℤ) ≤ p*a := by exact_mod_cast num
  have m : (p:ℤ)*(a+n) ≤ d+1 := by exact_mod_cast mass
  have g : (d:ℤ)+1 < 4*f := by exact_mod_cast big
  have lt : 4*(f:ℤ)-(d+1) ≤ p*(a-n) := by linarith
  have st := pow_le_pow_left₀ (by linarith : (0:ℤ) ≤ 4*f-(d+1)) lt 2
  have out : (4*(f:ℤ)-(d+1))^2 ≤ p*c*(d+1) := by
    linarith [mul_le_mul_of_nonneg_left gap (sq_nonneg (p:ℤ)),
      mul_le_mul_of_nonneg_left m (by positivity : (0:ℤ) ≤ p*c)]
  have cast : ((↑(4*f-(d+1)):ℤ))^2 ≤ p*c*(d+1) := by
    rw [Nat.cast_sub big.le]
    push_cast
    exact out
  exact_mod_cast cast

/-- The finite test for the integer rate. -/
def Excludes (d R : ℕ) : Prop :=
  ∀ f : ℕ, R < f → 2*f ≤ d+1 →
    (2*(d+1) < (4*f-(d+1))^2 ∧ (3 ∣ f → 6*(d+1) < (4*f-(d+1))^2))

theorem small (hd : d ≤ 10) : Excludes d 3 := by
  intro f gt le
  have : f = 4 ∨ f = 5 := by omega
  have low : 5 ≤ 4*f-(d+1) := by omega
  have := Nat.pow_le_pow_left low 2
  constructor
  · omega
  · intro h
    omega

def Tail (s : State d B) (b : ℚ) : Prop :=
  ∀ p : State d B, Reach s p → 2 ≤ p.m → ∀ a : p.Child, (p.child a).m = 1 →
    ∀ t, Reach (p.child a) t → cost t ≤ cost p+b

def Contact (root : State d B) (R : ℕ) : Prop :=
  ∀ (s : State d B) (e f : ℕ), History root s e → e ≤ R → R < f →
    ∀ a : s.Child, Least e f a s.edge.b →
    ((s.child a).m = 1 → ∀ t, Reach (s.child a) t →
      cost t ≤ cost s+s.edge.b ∨
      (R = 3 ∧ f = 4 ∧ e ≤ 2 ∧ 4*s.edge.b ≤ cost s ∧
        ∃ γ : ℚ, 2*γ ≤ 11*s.edge.b ∧ cost t ≤ cost s+2*γ-s.edge.b)) ∧
    (2 ≤ (s.child a).m → Tail (s.child a) s.edge.b)

theorem same_grid {v : ℕ} (dv : f ∣ v) (pos : 0 < f) (vp : 0 < v)
    (hm : 2 ≤ s.m) (load : v*s.m ≤ f*3) : v = f := by
  obtain ⟨q,rfl⟩ := dv
  by_contra ne
  have qpos : 1 < q := by
    by_contra! h
    have eq : q = 0 ∨ q = 1 := by omega
    rcases eq with eq|eq
    · subst q
      simp at vp
    · subst q
      simp at ne
  have lo := Nat.mul_le_mul (Nat.mul_le_mul_left f qpos) hm
  omega

set_option maxHeartbeats 700000 in
theorem segment (path : Reach s t) (short : Tail s b)
    (fp : 0 < f) (hg : s.G.Integral f) (me : 2 ≤ s.m) (maxm : s.m ≤ 3)
    (hb : 0 ≤ b) (br : b ≤ s.r) (ha : s.m*b ≤ s.A)
    (hk : (k:ℚ) ≤ f*s.r) (inv : (s.h:ℚ)+s.m+f*b/2 ≤ d+k) :
    (t.h:ℚ)+1 ≤ d+1+f*cost t/2 := by
  induction path generalizing k with
  | @here s =>
    have lt := hk.trans_lt (mul_lt_mul_of_pos_left s.grow (by positivity))
    have mt : (2:ℚ) ≤ s.m := by exact_mod_cast me
    have lo := mul_le_mul_of_nonneg_left
      (mul_le_mul_of_nonneg_right mt s.edge.pos.le) (Nat.cast_nonneg (α:=ℚ) f)
    unfold cost
    linarith [mul_nonneg (Nat.cast_nonneg (α:=ℚ) f) (positive_intercept s),
      mul_nonneg (Nat.cast_nonneg (α:=ℚ) f) hb]
  | @next s t a tail ih =>
    obtain ⟨v,least,ef,fn,pay⟩ := least_step s fp hg a
    have grid := s.G.shift_grid hg least.2.1 least.2.2.1
    have lt := hk.trans_lt (mul_lt_mul_of_pos_left s.grow (by positivity))
    have pos := (s.child a).credit.2.1
    have ne : (s.child a).m ≤ s.m :=
      Nat.le_of_mul_le_mul_left ((Nat.mul_le_mul_right _ ef).trans fn) fp
    by_cases one : (s.child a).m = 1
    · rw [one,Nat.mul_one] at fn
      have gap := short s .here me a one t tail
      have rem : (t.h:ℚ)+1+k ≤ s.h+1+f*s.edge.b+v*(cost t-cost s) := by
        rcases pay with ⟨j,hj⟩ | ⟨eq,_⟩
        · have close := after_one a tail least.1 grid one (k:=j) hj.ge
          linarith
        · subst v
          exact after_one a tail fp grid one lt.le
      have fee := mul_le_mul_of_nonneg_right (by exact_mod_cast fn : (v:ℚ) ≤ f*s.m) hb
      have ke : (f:ℚ) ≤ v := by exact_mod_cast ef
      have delta := mul_le_mul_of_nonneg_left
        (show cost t-cost s ≤ b by linarith)
        (show (0:ℚ) ≤ 2*v-f by linarith [Nat.cast_nonneg (α:=ℚ) v])
      have mt : (2:ℚ) ≤ s.m := by exact_mod_cast me
      have extra := mul_le_mul_of_nonneg_left
        (mul_le_mul_of_nonneg_left (br.trans s.grow.le) (sub_nonneg.mpr mt))
        (Nat.cast_nonneg (α:=ℚ) f)
      unfold cost at rem delta ⊢
      linarith [mul_le_mul_of_nonneg_left ha (Nat.cast_nonneg (α:=ℚ) f)]
    · have two : 2 ≤ (s.child a).m := by omega
      have vf := same_grid least.2.1 fp least.1 two (fn.trans (Nat.mul_le_mul_left f maxm))
      subst v
      have mn : ((s.child a).m:ℚ) ≤ s.m := by exact_mod_cast ne
      have ah : (s.child a).m*b ≤ (s.child a).A := by
        change _ ≤ s.A+((s.m:ℚ)-(s.child a).m)*s.edge.b
        linarith [mul_le_mul_of_nonneg_right mn hb,
          mul_nonneg (sub_nonneg.mpr mn) s.edge.pos.le]
      have step := fun (i : ℕ) => ih (k:=i) (fun p route => short p (.next a route)) grid two
        (ne.trans maxm) (br.trans s.grow.le) ah
      have hh : (s.child a).h = s.h+1 := rfl
      rcases pay with gr|⟨_,hz⟩
      · apply step (k+1)
        · push_cast
          exact grid_tick gr lt
        · rw [hh]
          push_cast
          linarith
      · have drop : (s.child a).m ≠ s.m := by
          intro eq
          rw [eq,sub_self,mul_zero,zero_mul] at hz
          norm_num at hz
        apply step k lt.le
        rw [hh]
        push_cast
        have low : (s.child a).m+1 ≤ s.m := by omega
        linarith [show ((s.child a).m:ℚ)+1 ≤ s.m by exact_mod_cast low]

variable {K : ℕ}

set_option maxHeartbeats 750000 in
theorem rate_path (reg : Contact root K) (dk : d ≤ 4*K+1)
    (path : Reach s t) (pre : History root s e) (ep : 0 < e) (lt : e ≤ K)
    (hg : s.G.Integral e) (cap : e*s.m ≤ d)
    (hk : (k:ℚ) ≤ e*s.r) (inv : s.h+s.m ≤ d+k) :
    (t.h:ℚ)+1 ≤ d+1+(K:ℚ)*cost t := by
  induction path generalizing e k with
  | @here s =>
    have lo := hk.trans_lt (mul_lt_mul_of_pos_left s.grow (by positivity))
    have ha := positive_intercept s
    have m1 : 1 ≤ (s.m:ℚ) := by exact_mod_cast s.credit.2.1
    have low : s.edge.b ≤ cost s := by
      unfold cost
      linarith [mul_le_mul_of_nonneg_right m1 s.edge.pos.le]
    have hb : (s.h:ℚ) ≤ d+k := by exact_mod_cast (show s.h ≤ d+k by omega)
    have e1 : (e:ℚ) ≤ K := by exact_mod_cast lt
    linarith [mul_le_mul_of_nonneg_right e1 (s.edge.pos.le.trans low),
      mul_le_mul_of_nonneg_left low (Nat.cast_nonneg (α:=ℚ) e)]
  | @next s t a tail ih =>
    obtain ⟨f,least,pay⟩ := least_step s ep hg a
    have grid := s.G.shift_grid hg least.2.1 least.2.2.1
    rcases le_or_gt f K with small|cross
    · obtain ⟨j,hj,ij⟩ := before_crossing hk inv ep a pay
      exact ih (.next pre a least) least.1 small grid (pay.2.1.trans cap) hj ij
    obtain ⟨ef,fn,charge⟩ := pay
    obtain ⟨j,hj⟩ : Grid f s.edge.b := charge.elim id (fun eq => by have := eq.1; omega)
    have before := hk.trans_lt (mul_lt_mul_of_pos_left s.grow (by positivity))
    have earlier : (s.h:ℚ) ≤ d+k := by exact_mod_cast (show s.h ≤ d+k by omega)
    have bound := reg s e f pre lt cross a least
    have pn := (s.child a).credit.2.1
    by_cases ne : (s.child a).m = 1
    · have rem := after_one a tail least.1 grid ne (k:=j) hj.ge
      rcases bound.1 ne t tail with delta | ⟨eq,four,two,paid,γ,sep,stop⟩
      case inr =>
        subst K f
        have eb := mul_le_mul_of_nonneg_right
          (by exact_mod_cast two : (e:ℚ) ≤ 2) s.edge.pos.le
        norm_num at rem hj ⊢
        linarith only [rem,hj,eb,before,earlier,paid,sep,stop]
      rw [ne,Nat.mul_one] at fn
      have costT : 0 ≤ cost t := add_nonneg (positive_intercept t)
        (mul_nonneg (Nat.cast_nonneg _) t.edge.pos.le)
      have e1 : (e:ℚ) ≤ K := by exact_mod_cast lt
      have fee := mul_le_mul_of_nonneg_left (show cost t-cost s ≤ s.edge.b by linarith)
        (sub_nonneg.mpr (by exact_mod_cast ef : (e:ℚ) ≤ f))
      have load := mul_le_mul_of_nonneg_right (by exact_mod_cast fn : (f:ℚ) ≤ e*s.m) s.edge.pos.le
      have intercept := mul_nonneg (Nat.cast_nonneg (α:=ℚ) e) (positive_intercept s)
      have up := mul_le_mul_of_nonneg_right e1 costT
      unfold cost at fee
      unfold cost at rem up ⊢
      linarith
    · have two : 2 ≤ (s.child a).m := by omega
      have three : (s.child a).m ≤ 3 := by
        by_contra! bad
        have l := Nat.mul_le_mul_left f (show 4 ≤ (s.child a).m by omega)
        omega
      obtain ⟨q,dq⟩ := least.2.1
      have qp : 2 ≤ q := by
        by_contra! h
        have l := Nat.mul_le_mul_left e (show q ≤ 1 by omega)
        rw [Nat.mul_one,← dq] at l
        omega
      have twice : e*2 ≤ f := (Nat.mul_le_mul_left e qp).trans_eq dq.symm
      have big : 2*(s.child a).m ≤ s.m := by
        apply Nat.le_of_mul_le_mul_left _ ep
        rw [← Nat.mul_assoc]
        exact (Nat.mul_le_mul_right _ twice).trans fn
      have ha : (s.child a).m*s.edge.b ≤ (s.child a).A := by
        change _ ≤ s.A+((s.m:ℚ)-(s.child a).m)*s.edge.b
        have ge : 2*((s.child a).m:ℚ) ≤ s.m := by exact_mod_cast big
        linarith [positive_intercept s,mul_le_mul_of_nonneg_right ge s.edge.pos.le]
      have init : ((s.child a).h:ℚ)+(s.child a).m+f*s.edge.b/2 ≤ d+j := by
        change (↑(s.h+1):ℚ)+(s.child a).m+f*s.edge.b/2 ≤ d+j
        have u : (s.h:ℚ)+1+(s.child a).m ≤ d+k := by
          exact_mod_cast (show s.h+1+(s.child a).m ≤ d+k by omega)
        have v : (e:ℚ)*2 ≤ f := by exact_mod_cast twice
        push_cast
        linarith [mul_le_mul_of_nonneg_right v s.edge.pos.le]
      have final := segment tail (bound.2 two) least.1 grid two three s.edge.pos.le
        le_rfl ha (k:=j) hj.ge init
      have fk : (f:ℚ) ≤ 2*K := by
        have := Nat.mul_le_mul_left f two
        exact_mod_cast (show f ≤ 2*K by omega)
      have costT : 0 ≤ cost t := add_nonneg (positive_intercept t)
        (mul_nonneg (Nat.cast_nonneg _) t.edge.pos.le)
      linarith [mul_le_mul_of_nonneg_right fk costT]

theorem depth {G : Series} (hd : 1 ≤ d) (kp : 1 ≤ K) (dk : d ≤ 4*K+1)
    (hg : G.Integral 1) (hc : G.Cap B) (hp : G.Pivot d 0 0)
    (reg : Contact (State.startAt G hg hc hd hp) K)
    (path : Reach (State.startAt G hg hc hd hp) t) :
    t.h+1 ≤ d+1+K*B := by
  have h := rate_path reg dk path .start (by decide) kp hg
    (by change 1*d ≤ d; simp) (k:=0) (by change (↑(0:ℕ):ℚ) ≤ 1*0; norm_num)
    (by change 0+d ≤ d+0; omega)
  have goal : (t.h:ℚ)+1 ≤ d+1+K*(B:ℚ) :=
    h.trans (add_le_add le_rfl (mul_le_mul_of_nonneg_left t.upper (by positivity)))
  exact_mod_cast goal

/-- The obstruction in terms of leading locations, before the scalar estimate. -/
def Packed (d f : ℕ) : Prop :=
  ∃ a n p c : ℕ, 2*f ≤ p*a ∧ p*(a+n) ≤ d+1 ∧
    ((a:ℤ)-n)^2 ≤ c*(a+n) ∧ (p*c ≤ 2 ∨ (3 ∣ f ∧ p*c ≤ 6))

theorem exclude (ex : Excludes d R) (dk : d ≤ 4*R) (gt : R < f) :
    ¬ Packed d f := by
  rintro ⟨a,n,p,c,num,mass,gap,split⟩
  have lef : 2*f ≤ d+1 := num.trans ((Nat.mul_le_mul_left _ (Nat.le_add_right a n)).trans mass)
  have h := location_bound a n p c num mass gap (by omega)
  rcases split with lo | ⟨dv,lo⟩
  · exact (ex f gt lef).1.not_ge (h.trans (Nat.mul_le_mul_right _ lo))
  · exact ((ex f gt lef).2 dv).not_ge (h.trans (Nat.mul_le_mul_right _ lo))

theorem orbit_depth {G : Series} (hd : 1 ≤ d) (kp : 1 ≤ R) (dk : d ≤ 4*R)
    (hg : G.Integral 1) (hc : G.Cap B) (hp : G.Pivot d 0 0)
    (ex : Excludes d R)
    (analytic : (∀ f, R < f → ¬ Packed d f) → Contact (State.startAt G hg hc hd hp) R)
    (path : Reach (State.startAt G hg hc hd hp) t) :
    t.h+1 ≤ d+1+R*B :=
  depth hd kp (by omega) hg hc hp (analytic (fun _ => exclude ex dk)) path

/-- The nonzero residue at the only possible two-quartet split. -/
theorem quartet_residue {F : Type} [Field F] [CharZero F] (c : F)
    (eq : 7*c^2-18*c-9 = 0) : (7*c-9)/3 ≠ 0 := by
  intro h
  have e := (div_eq_zero_iff.mp h).resolve_right (by norm_num)
  have sq : (7*c-9)^2 = 144 := by linear_combination 7*eq
  rw [e] at sq
  norm_num at sq

end OrbitRate
