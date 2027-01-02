import KPJump

/- If the center loses its divisor pair, a short terminal segment
   cannot improve on the last supported grid, even if many roots
   of the derivative numerator subsequently split. -/
set_option autoImplicit false
noncomputable section
open Resolution Physical OrbitDepth FixedGap
namespace KPJump

variable {d B e f k j L : ℕ} {s t root : State d B} {b c : ℚ}

theorem subgrid (dv : e ∣ f) (g : Grid e b) : Grid f b := by
  obtain ⟨a,rfl⟩ := dv
  obtain ⟨n,h⟩ := g
  refine ⟨a*n,?_⟩
  push_cast
  rw [← h]
  ring

theorem tail (path : Reach s t) (ep : 0 < e) (hg : s.G.Integral e)
    (cap : e*s.m ≤ L) (grid : Grid e b) (br : b ≤ s.r)
    (base : c+(s.r-b) ≤ s.A+s.m*s.r)
    (prev : (k:ℚ) ≤ e*(s.r-b)) (inv : s.h+s.m ≤ j+k) :
    (t.h:ℚ)+1 ≤ j+L*(cost t-c) := by
  induction path generalizing e k with
  | @here s =>
    have mp := s.credit.2.1
    have em : e ≤ L := (Nat.le_mul_of_pos_right _ mp).trans cap
    have low : s.r-b ≤ cost s-c := by
      unfold cost
      linarith [mul_le_mul_of_nonneg_left s.grow.le (Nat.cast_nonneg (α:=ℚ) s.m)]
    have idx : (s.h:ℚ)+1 ≤ j+k := by exact_mod_cast (show s.h+1 ≤ j+k by omega)
    linarith [mul_le_mul_of_nonneg_right (by exact_mod_cast em : (e:ℚ) ≤ L)
      (sub_nonneg.mpr br),mul_le_mul_of_nonneg_left low (Nat.cast_nonneg (α:=ℚ) L)]
  | @next s t a rest ih =>
    obtain ⟨f,least,chg⟩ := least_step s ep hg a
    have hg' := s.G.shift_grid hg least.2.1 least.2.2.1
    obtain ⟨ef,fn,pay⟩ := chg
    have nm := Nat.le_of_mul_le_mul_left ((Nat.mul_le_mul_right _ ef).trans fn) ep
    have mono : c+((s.child a).r-b) ≤ (s.child a).A+(s.child a).m*(s.child a).r := by
      change c+(s.edge.b-b) ≤ s.A+((s.m:ℚ)-(s.child a).m)*s.edge.b+
        (s.child a).m*s.edge.b
      have mp : (1:ℚ) ≤ s.m := by exact_mod_cast s.credit.2.1
      linarith [mul_le_mul_of_nonneg_left s.grow.le (sub_nonneg.mpr mp)]
    have grd := subgrid least.2.1 grid
    have before : (k:ℚ) < f*(s.edge.b-b) :=
      (prev.trans (mul_le_mul_of_nonneg_right
        (by exact_mod_cast ef) (sub_nonneg.mpr br))).trans_lt
          (mul_lt_mul_of_pos_left (by linarith [s.grow]) (by exact_mod_cast least.1))
    have hh : (s.child a).h = s.h+1 := rfl
    have step := fun {u : ℕ} => ih (k:=u) least.1 hg' (fn.trans cap) grd (br.trans s.grow.le) mono
    rcases pay with g|⟨_,hz⟩
    · obtain ⟨l,hl⟩ := grd
      have tick := grid_tick (k:=k+l) g (by push_cast; linarith)
      push_cast at tick
      exact step (u:=k+1) (by change (↑(k+1):ℚ) ≤ f*(s.edge.b-b); push_cast; linarith)
        (by omega)
    · have ne : (s.child a).m ≠ s.m := by
        intro eq
        rw [eq,sub_self,mul_zero,zero_mul] at hz
        norm_num at hz
      exact step before.le (by omega)

def Charts (root : State d B) : Prop :=
  ∀ (s t : State d B) (e f : ℕ), History root s e → e < f →
    ∀ a : s.Child, Least e f a s.edge.b → Reach (s.child a) t →
    Split d e f ∨ cost t ≤ cost s+s.edge.b

set_option maxHeartbeats 800000 in
theorem extract (charts : Charts root) (path : Reach s t) (pre : History root s e)
    (chain : Chain d j e) (hg : s.G.Integral e) (hk : (k:ℚ) ≤ e*s.r)
    (inv : s.h+s.m ≤ d+k) :
    ∃ i g, Chain d i g ∧ t.h+1 ≤ d+1+g*B := by
  induction path generalizing e k j with
  | @here s =>
    have mt : 1 ≤ (s.m:ℚ) := by exact_mod_cast s.credit.2.1
    have low : s.r ≤ B := by
      have up := s.upper
      linarith [s.grow,positive_intercept s,
        mul_le_mul_of_nonneg_right mt s.edge.pos.le]
    have kb : k ≤ e*B := by
      exact_mod_cast hk.trans (mul_le_mul_of_nonneg_left low (Nat.cast_nonneg (α:=ℚ) e))
    exact ⟨j,e,chain,by omega⟩
  | @next s t a rest ih =>
    have ep := positive chain
    obtain ⟨f,least,chg⟩ := least_step s ep hg a
    have hg' := s.G.shift_grid hg least.2.1 least.2.2.1
    obtain ⟨l,hl,il⟩ := before_crossing hk inv ep a chg
    have go := fun {i : ℕ} (ch : Chain d i f) => ih (.next pre a least) ch hg' hl il
    rcases chg.1.eq_or_lt with eq|lt
    · subst f; exact go chain
    rcases charts s t e f pre lt a least rest with split|short
    · exact go (.step chain lt split)
    have grid : Grid f s.edge.b := chg.2.2.elim id (by rintro ⟨eq,_⟩; omega)
    have start : cost s+((s.child a).r-s.edge.b) ≤
        (s.child a).A+(s.child a).m*(s.child a).r := by
      change s.A+s.m*s.edge.b+(s.edge.b-s.edge.b) ≤
        s.A+((s.m:ℚ)-(s.child a).m)*s.edge.b+(s.child a).m*s.edge.b
      exact le_of_eq (by ring)
    have nm := Nat.le_of_mul_le_mul_left
      ((Nat.mul_le_mul_right (s.child a).m chg.1).trans chg.2.1) ep
    have rem := tail rest least.1 hg' chg.2.1 grid le_rfl start
      (k:=0) (j:=d+k+1) (by change (↑0:ℚ) ≤ f*(s.edge.b-s.edge.b); simp)
      (by change s.h+1+(s.child a).m ≤ _; omega)
    have step := mul_le_mul_of_nonneg_left (show cost t-cost s ≤ s.edge.b by linarith)
      (show (0:ℚ) ≤ e*((s.m:ℚ)-1) from mul_nonneg (by positivity)
        (sub_nonneg.mpr (by exact_mod_cast s.credit.2.1)))
    have before := hk.trans_lt (mul_lt_mul_of_pos_left s.grow (by positivity))
    have up := mul_le_mul_of_nonneg_left (show cost t ≤ B from t.upper)
      (Nat.cast_nonneg (α:=ℚ) e)
    have est : (t.h:ℚ)+1 ≤ d+1+e*(B:ℚ) := by
      push_cast at rem
      unfold cost at rem step up
      linarith [mul_nonneg (Nat.cast_nonneg (α:=ℚ) e) (positive_intercept s)]
    exact ⟨j,e,chain,by exact_mod_cast est⟩

theorem depth {G : Series} (hd : 1 ≤ d)
    (hg : G.Integral 1) (hc : G.Cap B) (hp : G.Pivot d 0 0)
    (charts : Charts (State.startAt G hg hc hd hp))
    (path : Reach (State.startAt G hg hc hd hp) t) :
    ∃ i g, Chain d i g ∧ g^(2^i) ≤ (6*(d+1))^(2^i-1) ∧ t.h+1 ≤ d+1+g*B := by
  obtain ⟨i,g,h,z⟩ := extract charts path .start .base hg
    (k:=0) (by change (↑0:ℚ) ≤ 1*0; norm_num) (by change 0+d ≤ d+0; omega)
  exact ⟨i,g,h,hierarchy h,z⟩

end KPJump
