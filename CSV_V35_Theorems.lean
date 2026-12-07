import Mathlib

/-!
# Chromatic Spacetime Viscosity (CSV) — V3.5 Formal Verification Module
Covers the six core V3.4e–V3.4g mathematical & thermodynamic theorem blocks (24 theorems, 0 sorrys).
-/

namespace CSV.V35

noncomputable section

/-! ## Block 1: EOS Causality Ceiling, c_s = c Hard No-Go & V3.4f/g Lock (Eqs. 19, 22–23) -/

def cL_sq_ratio (w0 chi_c : ℝ) : ℝ :=
  w0 + (4 / 3 : ℝ) * chi_c / (1 + w0)

def vshear_sq_ratio (w0 chi_c : ℝ) : ℝ :=
  chi_c / (1 + w0)

theorem eos_causality_iff (w0 chi_c : ℝ) (hw : -1 < w0) :
    cL_sq_ratio w0 chi_c ≤ 1 ↔ chi_c ≤ (3 / 4 : ℝ) * (1 - w0 ^ 2) := by
  unfold cL_sq_ratio
  have hpos : 0 < 1 + w0 := by linarith
  constructor
  · intro h
    have h1 : (w0 + (4 / 3 : ℝ) * chi_c / (1 + w0)) * (1 + w0) ≤ 1 * (1 + w0) :=
      mul_le_mul_of_nonneg_right h hpos.le
    have h2 : (4 / 3 : ℝ) * chi_c / (1 + w0) * (1 + w0) = (4 / 3 : ℝ) * chi_c :=
      div_mul_cancel₀ _ hpos.ne'
    nlinarith
  · intro h
    have h1 : (4 / 3 : ℝ) * chi_c ≤ (1 - w0) * (1 + w0) := by nlinarith
    have h2 : (4 / 3 : ℝ) * chi_c / (1 + w0) ≤ 1 - w0 := (div_le_iff₀ hpos).2 h1
    linarith

theorem cs_eq_c_hard_nogo (chi_c : ℝ) (hχ : 0 < chi_c) :
    1 < cL_sq_ratio 1 chi_c := by
  unfold cL_sq_ratio
  linarith

theorem v34fg_ultrarelativistic_causal :
    cL_sq_ratio (1 / 3) (4 / 15) = 3 / 5 ∧ cL_sq_ratio (1 / 3) (4 / 15) < 1 := by
  unfold cL_sq_ratio
  norm_num

theorem v34fg_shear_speed_lock :
    vshear_sq_ratio (1 / 3) (4 / 15) = 1 / 5 ∧ vshear_sq_ratio (1 / 3) (4 / 15) < 1 := by
  unfold vshear_sq_ratio
  norm_num

/-! ## Block 2: Gate 2 Viscous 2×2 Determinant, K_{c,eff} & Strict Passivity (Eqs. 67–70) -/

def denom1 (Ω : ℝ) : ℂ :=
  1 - Complex.I * (Ω : ℂ)

def denom2 (α β Ω : ℝ) : ℂ :=
  (α : ℂ) * (1 - Complex.I * (Ω : ℂ)) + Complex.I * (Ω : ℂ) * (β : ℂ)

def denom_eff (α β Ω : ℝ) : ℂ :=
  1 - Complex.I * ((Ω * (1 - β / α) : ℝ) : ℂ)

def R_maxwell (Ω : ℝ) : ℂ :=
  1 / denom1 Ω

def x_par_c (Ω : ℝ) : ℂ :=
  ((2 / 3 : ℝ) : ℂ) + 2 * R_maxwell Ω

def x_perp_c (α β Ω : ℝ) : ℂ :=
  ((2 / 3 : ℝ) : ℂ) + ((8 / 3 : ℝ) : ℂ) * R_maxwell Ω -
    ((2 / 3 : ℝ) : ℂ) * Complex.I * (Ω : ℂ) * (β : ℂ) * R_maxwell Ω / denom2 α β Ω

def D_v (α β Ω : ℝ) : ℝ :=
  3 * (1 + Ω ^ 2) * (α ^ 2 + Ω ^ 2 * (α - β) ^ 2)

def re_x_perp (α β Ω : ℝ) : ℝ :=
  2 * (Ω ^ 4 * (α - β) ^ 2 + Ω ^ 2 * (4 * (α - β) ^ 2 + 2 * α ^ 2) + 5 * α ^ 2) / D_v α β Ω

def im_x_perp (α β Ω : ℝ) : ℝ :=
  2 * Ω * (Ω ^ 2 * (α - β) * (4 * α - 3 * β) + α * (4 * α - β)) / D_v α β Ω

lemma D_v_pos (α β Ω : ℝ) (hα : 0 < α) : 0 < D_v α β Ω := by
  unfold D_v
  have h1 : 0 < 1 + Ω ^ 2 := by positivity
  have h2 : 0 < α ^ 2 + Ω ^ 2 * (α - β) ^ 2 := by positivity
  positivity

lemma denom1_ne_zero (Ω : ℝ) : denom1 Ω ≠ 0 := by
  intro h
  have hre := congr_arg Complex.re h
  simp [denom1] at hre

lemma denom2_ne_zero (α β Ω : ℝ) (hα : 0 < α) : denom2 α β Ω ≠ 0 := by
  intro h
  have hre := congr_arg Complex.re h
  simp [denom2] at hre
  linarith

lemma denom_eff_ne_zero (α β Ω : ℝ) : denom_eff α β Ω ≠ 0 := by
  intro h
  have hre := congr_arg Complex.re h
  simp [denom_eff] at hre

private lemma I_pow_three : Complex.I ^ 3 = -Complex.I := by
  calc Complex.I ^ 3 = Complex.I ^ 2 * Complex.I := by ring
    _ = -1 * Complex.I := by rw [Complex.I_sq]
    _ = -Complex.I := by ring

private lemma I_pow_four : Complex.I ^ 4 = 1 := by
  calc Complex.I ^ 4 = (Complex.I ^ 2) ^ 2 := by ring
    _ = (-1) ^ 2 := by rw [Complex.I_sq]
    _ = 1 := by ring

private lemma I_pow_five : Complex.I ^ 5 = Complex.I := by
  calc Complex.I ^ 5 = Complex.I ^ 4 * Complex.I := by ring
    _ = 1 * Complex.I := by rw [I_pow_four]
    _ = Complex.I := by ring

private lemma I_pow_six : Complex.I ^ 6 = -1 := by
  calc Complex.I ^ 6 = Complex.I ^ 4 * Complex.I ^ 2 := by ring
    _ = 1 * (-1) := by rw [I_pow_four, Complex.I_sq]
    _ = -1 := by ring

private lemma I_pow_seven : Complex.I ^ 7 = -Complex.I := by
  calc Complex.I ^ 7 = Complex.I ^ 4 * Complex.I ^ 3 := by ring
    _ = 1 * (-Complex.I) := by rw [I_pow_four, I_pow_three]
    _ = -Complex.I := by ring

private lemma I_pow_eight : Complex.I ^ 8 = 1 := by
  calc Complex.I ^ 8 = (Complex.I ^ 4) ^ 2 := by ring
    _ = 1 ^ 2 := by rw [I_pow_four]
    _ = 1 := by ring

theorem gate2_2x2_det_order_g (α β Ω : ℝ) (hα : 0 < α) :
    (((4 / 3 : ℝ) : ℂ) + ((16 / 3 : ℝ) : ℂ) * R_maxwell Ω - 2 * x_perp_c α β Ω) *
      ((α : ℂ) + Complex.I * (β : ℂ) * (Ω : ℂ) * R_maxwell Ω) -
      ((4 / 3 : ℝ) : ℂ) * Complex.I * (β : ℂ) * (Ω : ℂ) * (R_maxwell Ω) ^ 2 = 0 := by
  have h1 := denom1_ne_zero Ω
  have h2 := denom2_ne_zero α β Ω hα
  dsimp only [R_maxwell, x_perp_c]
  field_simp [h1, h2]
  dsimp only [denom1, denom2]
  push_cast
  ring_nf
  simp [Complex.I_sq, Complex.I_mul_I, I_pow_three, I_pow_four, I_pow_five, I_pow_six, I_pow_seven, I_pow_eight]
  ring

theorem gate2_knee_renormalization (α β Ω : ℝ) (hα : 0 < α) :
    x_par_c Ω - x_perp_c α β Ω =
      -(((2 / 3 : ℝ) : ℂ)) / denom_eff α β Ω := by
  have h1 := denom1_ne_zero Ω
  have h2 := denom2_ne_zero α β Ω hα
  have h3 := denom_eff_ne_zero α β Ω
  have hαc : (α : ℂ) ≠ 0 := Complex.ofReal_ne_zero.mpr hα.ne'
  dsimp only [x_par_c, x_perp_c, R_maxwell]
  field_simp [h1, h2, h3]
  dsimp only [denom1, denom2, denom_eff]
  push_cast
  field_simp [hαc]
  ring_nf
  simp [Complex.I_sq, Complex.I_mul_I, I_pow_three, I_pow_four, I_pow_five, I_pow_six, I_pow_seven, I_pow_eight]
  ring

theorem gate2_screened_knee_ratio :
    (1 : ℝ) - (4 / 15 : ℝ) / (2 / 3 : ℝ) = 3 / 5 := by
  norm_num

theorem gate2_x_perp_re_im (α β Ω : ℝ) (hα : 0 < α) :
    x_perp_c α β Ω = (re_x_perp α β Ω : ℂ) + Complex.I * (im_x_perp α β Ω : ℂ) := by
  have h1 := denom1_ne_zero Ω
  have h2 := denom2_ne_zero α β Ω hα
  have hDv := D_v_pos α β Ω hα
  have hLHS :
      denom1 Ω * denom2 α β Ω * x_perp_c α β Ω =
      ((2 / 3 : ℝ) : ℂ) * denom1 Ω * denom2 α β Ω +
        ((8 / 3 : ℝ) : ℂ) * denom2 α β Ω -
        ((2 / 3 : ℝ) : ℂ) * Complex.I * (Ω : ℂ) * (β : ℂ) := by
    dsimp only [x_perp_c, R_maxwell]
    field_simp [h1, h2]
    ring_nf
  have hmul :
      denom1 Ω * denom2 α β Ω * x_perp_c α β Ω =
      denom1 Ω * denom2 α β Ω *
        ((re_x_perp α β Ω : ℂ) + Complex.I * (im_x_perp α β Ω : ℂ)) := by
    rw [hLHS]
    dsimp only [denom1, denom2]
    apply Complex.ext
    · simp
      unfold re_x_perp im_x_perp
      field_simp [hDv.ne']
      unfold D_v
      ring
    · simp
      unfold re_x_perp im_x_perp
      field_simp [hDv.ne']
      unfold D_v
      ring
  exact mul_left_cancel₀ (mul_ne_zero h1 h2) hmul

theorem gate2_x_perp_im_pos (α β Ω : ℝ) (hβ : 0 < β) (hαβ : β ≤ α) (hΩ : 0 < Ω) :
    0 < (x_perp_c α β Ω).im := by
  have hα : 0 < α := lt_of_lt_of_le hβ hαβ
  have him : (x_perp_c α β Ω).im = im_x_perp α β Ω := by
    rw [gate2_x_perp_re_im α β Ω hα]
    simp
  rw [him]
  unfold im_x_perp
  apply div_pos _ (D_v_pos α β Ω hα)
  have h_sub : 0 ≤ α - β := by linarith
  have h_4a3b : 0 < 4 * α - 3 * β := by linarith
  have h_4ab : 0 < 4 * α - β := by linarith
  have h_term1 : 0 ≤ Ω ^ 2 * (α - β) * (4 * α - 3 * β) := by positivity
  have h_term2 : 0 < α * (4 * α - β) := mul_pos hα h_4ab
  nlinarith

theorem gate2_x_perp_re_pos (α β Ω : ℝ) (hα : 0 < α) :
    0 < (x_perp_c α β Ω).re := by
  have hre : (x_perp_c α β Ω).re = re_x_perp α β Ω := by
    rw [gate2_x_perp_re_im α β Ω hα]
    simp
  rw [hre]
  unfold re_x_perp
  apply div_pos _ (D_v_pos α β Ω hα)
  positivity
/-! ## Block 3: Gate 2 Part A O(χΠ) Cancellation & Exact 2D Degeneracy (Eqs. 59–60) -/

theorem gate2_partA_exact_splitting (chi p1 p2 p3 : ℝ)
    (htrace : p1 + p2 + p3 = 0) (h1 : 1 - 2 * chi * p1 ≠ 0) (h2 : 1 - 2 * chi * p2 ≠ 0) :
    (1 + 2 * chi * p2) / (1 - 2 * chi * p1) - (1 + 2 * chi * p1) / (1 - 2 * chi * p2) =
      -4 * chi ^ 2 * p3 * (p1 - p2) / ((1 - 2 * chi * p1) * (1 - 2 * chi * p2)) := by
  have hp3 : p3 = -(p1 + p2) := by linarith
  rw [hp3]
  field_simp [h1, h2]
  ring

theorem gate2_partA_2d_degenerate (chi p1 p2 : ℝ)
    (htrace : p1 + p2 = 0) (h1 : 1 - 2 * chi * p1 ≠ 0) (h2 : 1 - 2 * chi * p2 ≠ 0) :
    (1 + 2 * chi * p2) / (1 - 2 * chi * p1) = (1 + 2 * chi * p1) / (1 - 2 * chi * p2) := by
  have hsplit := gate2_partA_exact_splitting chi p1 p2 0 (by linarith) h1 h2
  simp at hsplit
  linarith

/-! ## Block 4: Gate 1 Unified Multipliers & Ghost-Free Shear Positivity (Eqs. 44–45, 54) -/

theorem gate1_multiplier_dot_u (Gs uJu : ℝ) (hG : Gs ≠ 0) :
    let lam := -uJu / (6 * Gs)
    let zeta_dot_u := 2 * lam + uJu / Gs
    zeta_dot_u = -4 * lam := by
  dsimp only
  field_simp [hG]
  ring

theorem gate1_multiplier_trace_zero (Gs uJu : ℝ) (hG : Gs ≠ 0) :
    let lam := -uJu / (6 * Gs)
    let zeta_dot_u := 2 * lam + uJu / Gs
    2 * Gs * (4 * lam + zeta_dot_u) = 0 := by
  dsimp only
  field_simp [hG]
  ring

theorem gate1_multiplier_transverse_zero (Gs uJu Ju_b u_b : ℝ) (hG : Gs ≠ 0) :
    let lam := -uJu / (6 * Gs)
    let zeta_dot_u := 2 * lam + uJu / Gs
    let zeta_b := -2 * lam * u_b + Ju_b / Gs
    2 * Gs * (lam * u_b + (1 / 2 : ℝ) * (zeta_dot_u * u_b - zeta_b)) + Ju_b = 0 := by
  dsimp only
  field_simp [hG]
  ring

theorem gate1_shear_energy_nonneg (Gs p11 p22 p33 p12 p13 p23 : ℝ) (hG : 0 < Gs) :
    0 ≤ (1 / (4 * Gs)) *
      (p11 ^ 2 + p22 ^ 2 + p33 ^ 2 + 2 * p12 ^ 2 + 2 * p13 ^ 2 + 2 * p23 ^ 2) := by
  positivity

/-! ## Block 5: Second Law, RTA/Grad-14 Ratio, Dual-Branch KSS & s_0 Sign (Eqs. 24–26, 30–32) -/

theorem second_law_entropy_prod_nonneg (Pi_sq η_eff T : ℝ)
    (hPi : 0 ≤ Pi_sq) (hη : 0 < η_eff) (hT : 0 < T) :
    0 ≤ Pi_sq / (2 * η_eff * T) := by
  positivity

theorem beta2_rta_over_grad14 (ε : ℝ) (hε : 0 < ε) :
    (15 / (8 * ε)) / (9 / (4 * ε)) = 5 / 6 := by
  field_simp [hε.ne']
  ring

theorem kss_screened_density_cancel (ε T K_c : ℝ) (hε : 0 < ε) (hT : 0 < T) :
    ((4 / 15 : ℝ) * ε * K_c) / ((4 / 3 : ℝ) * ε / T) = (1 / 5 : ℝ) * T * K_c := by
  field_simp [hε.ne', hT.ne']
  ring

theorem kss_crossover_continuity (κ_G K_c ρ ρ_causal c T : ℝ)
    (hκ : κ_G = (4 / 15 : ℝ) * ρ_causal * c ^ 2 * K_c)
    (hρ : 0 < ρ) (hc : 0 < c) :
    3 * κ_G * T / (4 * (ρ * c ^ 2)) = (ρ_causal / ρ) * ((1 / 5 : ℝ) * T * K_c) := by
  rw [hκ]
  field_simp [hρ.ne', hc.ne']
  ring

theorem kss_positive_s0_worsens (η s s0 : ℝ)
    (hη : 0 < η) (hs : 0 < s) (hs0 : 0 < s0) :
    η / (s + s0) < η / s := by
  rw [div_lt_div_iff₀ (by linarith) hs]
  nlinarith

/-! ## Block 6: Gate 3 Two-Channel Kinetic Derivation of Matthiessen Closure (Eqs. 17–18, 34) -/

def eta_pw (κ_G chi_c ρ c K_c : ℝ) : ℝ :=
  min κ_G (chi_c * ρ * c ^ 2 * K_c)

def eta_mat (κ_G chi_c ρ c K_c : ℝ) : ℝ :=
  1 / (1 / κ_G + 1 / (chi_c * ρ * c ^ 2 * K_c))

def rho_causal (κ_G chi_c c K_c : ℝ) : ℝ :=
  κ_G / (chi_c * c ^ 2 * K_c)

def eta_two_channel (κ_G chi_c ρ c K_c : ℝ) : ℝ :=
  chi_c * ρ * c ^ 2 * (K_c / (1 + ρ / rho_causal κ_G chi_c c K_c))

theorem mechA_equals_matthiessen (κ_G chi_c ρ c K_c : ℝ)
    (hκ : 0 < κ_G) (hχ : 0 < chi_c) (hρ : 0 < ρ) (hc : 0 < c) (hK : 0 < K_c) :
    eta_two_channel κ_G chi_c ρ c K_c = eta_mat κ_G chi_c ρ c K_c := by
  unfold eta_two_channel eta_mat rho_causal
  have h1 : 0 < chi_c * c ^ 2 * K_c := by positivity
  have h2 : 0 < chi_c * ρ * c ^ 2 * K_c := by positivity
  have h3 : 0 < 1 + ρ / (κ_G / (chi_c * c ^ 2 * K_c)) := by positivity
  have h4 : 0 < 1 / κ_G + 1 / (chi_c * ρ * c ^ 2 * K_c) := by positivity
  field_simp [hκ.ne', hχ.ne', hρ.ne', hc.ne', hK.ne', h1.ne', h2.ne', h3.ne', h4.ne']
  ring

theorem matthiessen_le_piecewise (κ_G chi_c ρ c K_c : ℝ)
    (hκ : 0 < κ_G) (hχ : 0 < chi_c) (hρ : 0 < ρ) (hc : 0 < c) (hK : 0 < K_c) :
    eta_mat κ_G chi_c ρ c K_c ≤ eta_pw κ_G chi_c ρ c K_c := by
  unfold eta_mat eta_pw
  have hscr : 0 < chi_c * ρ * c ^ 2 * K_c := by positivity
  have hsum : 0 < 1 / κ_G + 1 / (chi_c * ρ * c ^ 2 * K_c) := by positivity
  apply le_min
  · rw [div_le_iff₀ hsum]
    have h1 : 0 < κ_G / (chi_c * ρ * c ^ 2 * K_c) := by positivity
    have h2 : κ_G * (1 / κ_G + 1 / (chi_c * ρ * c ^ 2 * K_c)) =
        1 + κ_G / (chi_c * ρ * c ^ 2 * K_c) := by
      field_simp [hκ.ne', hscr.ne']
      ring
    linarith
  · rw [div_le_iff₀ hsum]
    have h1 : 0 < chi_c * ρ * c ^ 2 * K_c / κ_G := by positivity
    have h2 : (chi_c * ρ * c ^ 2 * K_c) * (1 / κ_G + 1 / (chi_c * ρ * c ^ 2 * K_c)) =
        chi_c * ρ * c ^ 2 * K_c / κ_G + 1 := by
      field_simp [hκ.ne', hscr.ne']
      ring
    linarith

theorem matthiessen_at_crossover (κ_G chi_c c K_c : ℝ)
    (hκ : 0 < κ_G) (hχ : 0 < chi_c) (hc : 0 < c) (hK : 0 < K_c) :
    eta_mat κ_G chi_c (rho_causal κ_G chi_c c K_c) c K_c = κ_G / 2 := by
  unfold eta_mat rho_causal
  have h1 : 0 < chi_c * c ^ 2 * K_c := by positivity
  field_simp [hκ.ne', hχ.ne', hc.ne', hK.ne', h1.ne']
  ring

end

end CSV.V35
