import OrbitDepth

/- When K-fold conjugate disks cannot all contain pairs of the same
   sign, the last K-grid segment has weight two or ends quickly. -/
set_option autoImplicit false
noncomputable section
open Resolution Physical OrbitDepth
namespace FixedGap

variable {d B K e f k : ℕ} {s t root : State d B} {b : ℚ}

theorem compose {p : State d B} (h : Reach s t) (g : Reach t p) : Reach s p := by
  induction h with
  | here => exact g
  | next a _ ih => exact .next a (ih g)

/-- If a two-point disk is followed until its first simple child,
    the remaining cost is bounded by the entry exponent b. -/
def Short (s : State d B) (b : ℚ) : Prop :=
  ∀ p : State d B, Reach s p → p.m = 2 → ∀ a : p.Child, (p.child a).m = 1 →
    ∀ t, Reach (p.child a) t → cost t ≤ cost p+b

def Regular (root : State d B) (K : ℕ) : Prop :=
  ∀ (s : State d B) (e f : ℕ), History root s e → e < K → K ≤ f →
    ∀ a : s.Child, Least e f a s.edge.b →
    ((s.child a).m = 1 → ∀ t, Reach (s.child a) t → cost t ≤ cost s+s.edge.b) ∧
    ((s.child a).m = 2 → Short (s.child a) s.edge.b)

theorem positive_intercept (s : State d B) : 0 ≤ s.A := by
  have hp := s.pivot.first
  rw [Series.slice_coeff,add_sub_cancel_right] at hp
  obtain ⟨k,hk⟩ := s.integral _ _ hp
  exact nonneg_of_mul_nonneg_right ((Nat.cast_nonneg k).trans hk.ge)
    (by exact_mod_cast s.credit.1 : (0:ℚ) < s.e)

theorem after_one (a : s.Child) (path : Reach (s.child a) t)
    (hf : 0 < f) (hg : (s.child a).G.Integral f) (ne : (s.child a).m = 1)
    (hk : (k:ℚ) ≤ f*s.edge.b) :
    (t.h:ℚ)+1+k ≤ s.h+1+f*s.edge.b+f*(cost t-cost s) := by
  have rem := simple_tail path hf hg ne (k:=k) hk
  have eq : (s.child a).A = cost s-s.edge.b := by
    change s.A+((s.m:ℚ)-(s.child a).m)*s.edge.b = s.A+s.m*s.edge.b-s.edge.b
    rw [show ((s.child a).m:ℚ) = 1 by exact_mod_cast ne]
    ring
  rw [eq,show (s.child a).h = s.h+1 from rfl] at rem
  push_cast at rem
  linarith

theorem double_segment (path : Reach s t) (short : Short s b)
    (kp : 0 < K) (hg : s.G.Integral K) (me : s.m = 2)
    (hb : 0 ≤ b) (ha : 2*b ≤ s.A)
    (hk : (k:ℚ) ≤ K*s.r) (inv : (s.h:ℚ)+K*b/2 ≤ d+k) :
    (t.h:ℚ)+1 ≤ d+1+K*cost t/2 := by
  induction path generalizing k with
  | @here s =>
    have lt := hk.trans_lt (mul_lt_mul_of_pos_left s.grow (by positivity))
    unfold cost
    rw [show (s.m:ℚ) = 2 by exact_mod_cast me]
    linarith [mul_le_mul_of_nonneg_left ha (Nat.cast_nonneg (α:=ℚ) K),
      mul_nonneg (Nat.cast_nonneg (α:=ℚ) K) hb]
  | @next s t a tail ih =>
    obtain ⟨f,least,ef,fn,pay⟩ := least_step s kp hg a
    have grid := s.G.shift_grid hg least.2.1 least.2.2.1
    have lt := hk.trans_lt (mul_lt_mul_of_pos_left s.grow (by positivity))
    have pos := (s.child a).credit.2.1
    rw [me] at fn
    by_cases ne : (s.child a).m = 1
    · rw [ne,Nat.mul_one] at fn
      have gap := short s .here me a ne t tail
      have rem : (t.h:ℚ)+1+k ≤ s.h+1+K*s.edge.b+f*(cost t-cost s) := by
        rcases pay with ⟨j,hj⟩ | ⟨eq,_⟩
        · have close := after_one a tail least.1 grid ne (k:=j) hj.ge
          linarith
        · subst f
          exact after_one a tail kp grid ne lt.le
      have fee := mul_le_mul_of_nonneg_right (by exact_mod_cast fn : (f:ℚ) ≤ K*2) hb
      have ke : (K:ℚ) ≤ f := by exact_mod_cast ef
      have delta := mul_le_mul_of_nonneg_left
        (show cost t-cost s ≤ b by linarith)
        (show (0:ℚ) ≤ 2*f-K by linarith [Nat.cast_nonneg (α:=ℚ) K])
      have bal : cost s = s.A+2*s.edge.b := by
        unfold cost
        rw [show (s.m:ℚ) = 2 by exact_mod_cast me]
      linarith [mul_le_mul_of_nonneg_left ha (Nat.cast_nonneg (α:=ℚ) K),
        congrArg (fun x : ℚ => K*x) bal]
    · have le : (s.child a).m ≤ 2 :=
        Nat.le_of_mul_le_mul_left ((Nat.mul_le_mul_right _ ef).trans fn) kp
      have eq : (s.child a).m = 2 := by omega
      rw [eq] at fn
      have fk : f = K := by omega
      subst f
      have tick : Grid K s.edge.b := by
        rcases pay with g|⟨_,hz⟩
        · exact g
        · rw [show (s.m:ℚ) = 2 by exact_mod_cast me, show ((s.child a).m:ℚ) = 2 by exact_mod_cast eq,sub_self,mul_zero,zero_mul] at hz
          norm_num at hz
      have same : (s.child a).A = s.A := by
        change s.A+((s.m:ℚ)-(s.child a).m)*s.edge.b = s.A
        rw [show (s.m:ℚ) = 2 by exact_mod_cast me,
          show ((s.child a).m:ℚ) = 2 by exact_mod_cast eq]
        ring
      refine ih (fun p route => short p (.next a route)) grid eq
        (same.symm ▸ ha) (k:=k+1) ?_ ?_
      · push_cast
        exact grid_tick tick lt
      · change (↑(s.h+1):ℚ)+K*b/2 ≤ d+↑(k+1)
        push_cast
        linarith

end FixedGap
namespace FixedGap
open Resolution Physical OrbitDepth
variable {d B K e f k : ℕ} {s t root : State d B}

theorem before_crossing (hk : (k:ℚ) ≤ e*s.r) (inv : s.h+s.m ≤ d+k)
    (ep : 0 < e) (a : s.Child) (chg : Charge s.m e (s.child a).m f s.edge.b) :
    ∃ j : ℕ, (j:ℚ) ≤ f*(s.child a).r ∧ (s.child a).h+(s.child a).m ≤ d+j := by
  obtain ⟨ef,fn,pay⟩ := chg
  have nm := Nat.le_of_mul_le_mul_left ((Nat.mul_le_mul_right _ ef).trans fn) ep
  have lt := (hk.trans_lt (mul_lt_mul_of_pos_left s.grow (by positivity))).trans_le
    (mul_le_mul_of_nonneg_right (by exact_mod_cast ef : (e:ℚ) ≤ f) s.edge.pos.le)
  have hh : (s.child a).h = s.h+1 := rfl
  rcases pay with gr | ⟨_,hz⟩
  · exact ⟨k+1,by push_cast; exact grid_tick gr lt,by omega⟩
  · have ne : (s.child a).m ≠ s.m := by
      intro eq
      rw [eq,sub_self,mul_zero,zero_mul] at hz
      norm_num at hz
    exact ⟨k,lt.le,by omega⟩

set_option maxHeartbeats 750000 in
theorem gap_path (reg : Regular root K) (kp : 2 ≤ K) (dk : d ≤ 2*K)
    (path : Reach s t) (pre : History root s e) (ep : 0 < e) (lt : e < K)
    (hg : s.G.Integral e) (cap : e*s.m ≤ d)
    (hk : (k:ℚ) ≤ e*s.r) (inv : s.h+s.m ≤ d+k) :
    (t.h:ℚ)+1 ≤ d+1+((K:ℚ)-1)*cost t := by
  induction path generalizing e k with
  | @here s =>
    have lo := hk.trans_lt (mul_lt_mul_of_pos_left s.grow (by positivity))
    have ha := positive_intercept s
    have m1 : 1 ≤ (s.m:ℚ) := by exact_mod_cast s.credit.2.1
    have low : s.edge.b ≤ cost s := by
      unfold cost
      linarith [mul_le_mul_of_nonneg_right m1 s.edge.pos.le]
    have hb : (s.h:ℚ) ≤ d+k := by exact_mod_cast (show s.h ≤ d+k by omega)
    have e1 : (e:ℚ)+1 ≤ K := by exact_mod_cast lt
    linarith [mul_le_mul_of_nonneg_right e1 (s.edge.pos.le.trans low),
      mul_le_mul_of_nonneg_left low (Nat.cast_nonneg (α:=ℚ) e)]
  | @next s t a tail ih =>
    obtain ⟨f,least,pay⟩ := least_step s ep hg a
    have grid := s.G.shift_grid hg least.2.1 least.2.2.1
    rcases lt_or_ge f K with small|cross
    · obtain ⟨j,hj,ij⟩ := before_crossing hk inv ep a pay
      exact ih (.next pre a least) least.1 small grid (pay.2.1.trans cap) hj ij
    obtain ⟨ef,fn,charge⟩ := pay
    obtain ⟨j,hj⟩ : Grid f s.edge.b := charge.elim id (fun eq => by have := eq.1; omega)
    have before := hk.trans_lt (mul_lt_mul_of_pos_left s.grow (by positivity))
    have earlier : (s.h:ℚ) ≤ d+k := by exact_mod_cast (show s.h ≤ d+k by omega)
    have bound := reg s e f pre lt cross a least
    have le : (s.child a).m ≤ 2 := Nat.le_of_mul_le_mul_left
      ((fn.trans (cap.trans dk)).trans (by rw [Nat.mul_comm 2]; exact Nat.mul_le_mul_right 2 cross))
      least.1
    have pn := (s.child a).credit.2.1
    by_cases ne : (s.child a).m = 1
    · have rem := after_one a tail least.1 grid ne (k:=j) hj.ge
      have delta := bound.1 ne t tail
      rw [ne,Nat.mul_one] at fn
      have costT : 0 ≤ cost t := add_nonneg (positive_intercept t)
        (mul_nonneg (Nat.cast_nonneg _) t.edge.pos.le)
      have e1 : (e:ℚ)+1 ≤ K := by exact_mod_cast lt
      have fee := mul_le_mul_of_nonneg_left (show cost t-cost s ≤ s.edge.b by linarith)
        (sub_nonneg.mpr (by exact_mod_cast ef : (e:ℚ) ≤ f))
      have load := mul_le_mul_of_nonneg_right (by exact_mod_cast fn : (f:ℚ) ≤ e*s.m) s.edge.pos.le
      have intercept := mul_nonneg (Nat.cast_nonneg (α:=ℚ) e) (positive_intercept s)
      have up := mul_le_mul_of_nonneg_right e1 costT
      unfold cost at fee
      unfold cost at rem up ⊢
      linarith
    · have eq : (s.child a).m = 2 := by omega
      have fk : f = K := by rw [eq] at fn; omega
      subst f
      obtain ⟨q,dq⟩ := least.2.1
      have qp : 2 ≤ q := by
        by_contra! h
        have l := Nat.mul_le_mul_left e (show q ≤ 1 by omega)
        rw [Nat.mul_one,← dq] at l
        omega
      have twice : e*2 ≤ K := (Nat.mul_le_mul_left e qp).trans_eq dq.symm
      have m4 : 4 ≤ s.m := by
        apply Nat.le_of_mul_le_mul_left _ ep
        rw [eq] at fn
        exact le_trans (show e*4 ≤ K*2 by omega) fn
      have ha : 2*s.edge.b ≤ (s.child a).A := by
        change 2*s.edge.b ≤ s.A+((s.m:ℚ)-(s.child a).m)*s.edge.b
        have ge : 4 ≤ (s.m:ℚ) := by exact_mod_cast m4
        rw [show ((s.child a).m:ℚ) = 2 by exact_mod_cast eq]
        linarith [positive_intercept s,mul_le_mul_of_nonneg_right ge s.edge.pos.le]
      have init : ((s.child a).h:ℚ)+K*s.edge.b/2 ≤ d+j := by
        change (↑(s.h+1):ℚ)+K*s.edge.b/2 ≤ d+j
        have u : (s.h:ℚ)+1 ≤ d+k := by exact_mod_cast (show s.h+1 ≤ d+k by omega)
        have v : (e:ℚ)*2 ≤ K := by exact_mod_cast twice
        push_cast
        linarith [mul_le_mul_of_nonneg_right v s.edge.pos.le]
      have final := double_segment tail (bound.2 eq) (by omega : 0 < K) grid eq s.edge.pos.le ha
        (k:=j) hj.ge init
      have costT : 0 ≤ cost t := add_nonneg (positive_intercept t)
        (mul_nonneg (Nat.cast_nonneg _) t.edge.pos.le)
      have k2 : 2 ≤ (K:ℚ) := by exact_mod_cast kp
      linarith [mul_le_mul_of_nonneg_right k2 costT]

theorem fixed_gap {G : Series} (hd : 1 ≤ d) (kp : 2 ≤ K) (dk : d ≤ 2*K)
    (hg : G.Integral 1) (hc : G.Cap B) (hp : G.Pivot d 0 0)
    (reg : Regular (State.startAt G hg hc hd hp) K)
    (path : Reach (State.startAt G hg hc hd hp) t) :
    t.h+1 ≤ d+1+(K-1)*B := by
  have h := gap_path reg kp dk path .start (by decide) (by omega) hg
    (by change 1*d ≤ d; simp) (k:=0) (by change (↑(0:ℕ):ℚ) ≤ 1*0; norm_num)
    (by change 0+d ≤ d+0; omega)
  have pos : 0 ≤ (K:ℚ)-1 := by
    have : 2 ≤ (K:ℚ) := by exact_mod_cast kp
    linarith
  have goal : (t.h:ℚ)+1 ≤ d+1+↑(K-1)*(B:ℚ) := by
    rw [Nat.cast_sub (by omega : 1 ≤ K),Nat.cast_one]
    exact h.trans (add_le_add le_rfl (mul_le_mul_of_nonneg_left t.upper pos))
  exact_mod_cast goal

end FixedGap
