import Mathlib

namespace CSV.Framework

/-- CSV V3.2d density-screened causal shear viscosity `η_eff(ρ)` (Eq. 1). -/
noncomputable def eta_eff (kappa_G chi_c rho c K_c : ℝ) : ℝ :=
  min kappa_G (chi_c * rho * c ^ 2 * K_c)

/-- Effective shear viscosity is nonnegative for valid physical inputs. -/
theorem eta_eff_nonneg (kappa_G chi_c rho c K_c : ℝ)
    (hk : 0 ≤ kappa_G) (hchi : 0 ≤ chi_c) (hrho : 0 ≤ rho) (hK : 0 ≤ K_c) :
    0 ≤ eta_eff kappa_G chi_c rho c K_c := by
  unfold eta_eff
  have hprod : 0 ≤ chi_c * rho * c ^ 2 * K_c := by positivity
  exact le_min hk hprod

/-- Israel-Stewart causality theorem: characteristic shear wave speed squared
    `η_eff(ρ) / (ρ * K_c)` never exceeds `c^2` for any `ρ > 0` when `χ_c ≤ 1` (Eq. 2). -/
theorem israel_stewart_causal_bound
    (kappa_G chi_c rho c K_c : ℝ)
    (hchi1 : chi_c ≤ 1) (hrho : 0 < rho) (hK : 0 < K_c) :
    eta_eff kappa_G chi_c rho c K_c / (rho * K_c) ≤ c ^ 2 := by
  have hden : 0 < rho * K_c := mul_pos hrho hK
  have h1 : eta_eff kappa_G chi_c rho c K_c ≤ chi_c * rho * c ^ 2 * K_c := by
    unfold eta_eff
    exact min_le_right _ _
  have hassoc : chi_c * rho * c ^ 2 * K_c = chi_c * (rho * c ^ 2 * K_c) := by ring
  have h2 : chi_c * (rho * c ^ 2 * K_c) ≤ 1 * (rho * c ^ 2 * K_c) :=
    mul_le_mul_of_nonneg_right hchi1 (by positivity)
  have hsimp : 1 * (rho * c ^ 2 * K_c) = c ^ 2 * (rho * K_c) := by ring
  have h3 : eta_eff kappa_G chi_c rho c K_c ≤ c ^ 2 * (rho * K_c) := by linarith
  have h4 : eta_eff kappa_G chi_c rho c K_c / (rho * K_c) ≤
      (c ^ 2 * (rho * K_c)) / (rho * K_c) :=
    div_le_div_of_nonneg_right h3 hden.le
  have h5 : (c ^ 2 * (rho * K_c)) / (rho * K_c) = c ^ 2 := by
    rw [mul_div_assoc, div_self hden.ne', mul_one]
  linarith

/-- CSV V3.2d continuum lattice density matching Eq. (4) with hard ceiling `rho_ceil`. -/
noncomputable def lattice_density_eq4 (rho_0 beta g_bar delta_x c rho_ceil : ℝ) : ℝ :=
  min (rho_0 * (1 + beta * g_bar * (delta_x / c ^ 2))) rho_ceil

/-- CSV V3.2d dimensionally consistent viscous-stress lattice density (using stress norm
    `norm_Sigma` [Pa] multiplied by `tau_step` [s] over `kappa_G` [Pa*s]). -/
noncomputable def lattice_density_stress
    (rho_base norm_Sigma tau_step kappa_G delta_x ell_xel rho_ceil : ℝ) : ℝ :=
  min (rho_base * (1 + ((norm_Sigma * tau_step) / kappa_G) * (delta_x / ell_xel))) rho_ceil

/-- Formal equivalence between continuum Eq. (4) and the viscous-stress form under the
    dimensionally consistent constitutive bridge. -/
theorem lattice_density_bridge
    (rho_0 beta g_bar norm_Sigma tau_step kappa_G delta_x ell_xel c rho_ceil : ℝ)
    (hbridge : beta * g_bar / c ^ 2 = (norm_Sigma * tau_step) / (kappa_G * ell_xel)) :
    lattice_density_eq4 rho_0 beta g_bar delta_x c rho_ceil =
    lattice_density_stress rho_0 norm_Sigma tau_step kappa_G delta_x ell_xel rho_ceil := by
  unfold lattice_density_eq4 lattice_density_stress
  have hterm : beta * g_bar * (delta_x / c ^ 2) =
      ((norm_Sigma * tau_step) / kappa_G) * (delta_x / ell_xel) := by
    calc
      beta * g_bar * (delta_x / c ^ 2)
          = (beta * g_bar / c ^ 2) * delta_x := by simp only [div_eq_mul_inv]; ring
      _   = ((norm_Sigma * tau_step) / (kappa_G * ell_xel)) * delta_x := by rw [hbridge]
      _   = ((norm_Sigma * tau_step) / kappa_G) * (delta_x / ell_xel) := by
              simp only [div_eq_mul_inv, mul_inv]; ring
  rw [hterm]

/-- The dimensionless stress-to-lattice correction factor is nonnegative for valid inputs. -/
theorem factor_nonneg (norm_Sigma tau_step kappa_G delta_x ell_xel : ℝ)
    (hS : 0 ≤ norm_Sigma) (ht : 0 ≤ tau_step) (hk : 0 < kappa_G)
    (hd : 0 ≤ delta_x) (hl : 0 < ell_xel) :
    0 ≤ 1 + ((norm_Sigma * tau_step) / kappa_G) * (delta_x / ell_xel) := by
  have h1 : 0 ≤ (norm_Sigma * tau_step) / kappa_G := div_nonneg (mul_nonneg hS ht) hk.le
  have h2 : 0 ≤ delta_x / ell_xel := div_nonneg hd hl.le
  have h3 : 0 ≤ ((norm_Sigma * tau_step) / kappa_G) * (delta_x / ell_xel) := mul_nonneg h1 h2
  linarith

/-- Lattice density never exceeds the hard ceiling `rho_ceil`. -/
theorem lattice_le_ceiling
    (rho_base norm_Sigma tau_step kappa_G delta_x ell_xel rho_ceil : ℝ) :
    lattice_density_stress rho_base norm_Sigma tau_step kappa_G delta_x ell_xel rho_ceil ≤
    rho_ceil := by
  unfold lattice_density_stress
  exact min_le_right _ _

/-- Lattice density remains nonnegative for nonnegative base density and ceiling. -/
theorem lattice_nonneg
    (rho_base norm_Sigma tau_step kappa_G delta_x ell_xel rho_ceil : ℝ)
    (hb : 0 ≤ rho_base) (hS : 0 ≤ norm_Sigma) (ht : 0 ≤ tau_step) (hk : 0 < kappa_G)
    (hd : 0 ≤ delta_x) (hl : 0 < ell_xel) (hc : 0 ≤ rho_ceil) :
    0 ≤ lattice_density_stress rho_base norm_Sigma tau_step kappa_G delta_x ell_xel rho_ceil := by
  unfold lattice_density_stress
  have hF : 0 ≤ 1 + ((norm_Sigma * tau_step) / kappa_G) * (delta_x / ell_xel) :=
    factor_nonneg norm_Sigma tau_step kappa_G delta_x ell_xel hS ht hk hd hl
  have hprod : 0 ≤ rho_base * (1 + ((norm_Sigma * tau_step) / kappa_G) * (delta_x / ell_xel)) :=
    mul_nonneg hb hF
  exact le_min hprod hc

/-- Lattice density is monotone nondecreasing in the base density `rho_base`. -/
theorem lattice_monotone_in_base
    (norm_Sigma tau_step kappa_G delta_x ell_xel rho_ceil b1 b2 : ℝ)
    (hS : 0 ≤ norm_Sigma) (ht : 0 ≤ tau_step) (hk : 0 < kappa_G)
    (hd : 0 ≤ delta_x) (hl : 0 < ell_xel) (h12 : b1 ≤ b2) :
    lattice_density_stress b1 norm_Sigma tau_step kappa_G delta_x ell_xel rho_ceil ≤
    lattice_density_stress b2 norm_Sigma tau_step kappa_G delta_x ell_xel rho_ceil := by
  unfold lattice_density_stress
  have hF : 0 ≤ 1 + ((norm_Sigma * tau_step) / kappa_G) * (delta_x / ell_xel) :=
    factor_nonneg norm_Sigma tau_step kappa_G delta_x ell_xel hS ht hk hd hl
  refine min_le_min ?_ le_rfl
  exact mul_le_mul_of_nonneg_right h12 hF

/-- Physical field monotonicity: continuum Eq. (4) is monotone nondecreasing in `g_bar`. -/
theorem lattice_eq4_monotone_in_gbar
    (rho_0 beta delta_x c rho_ceil g1 g2 : ℝ)
    (hr : 0 ≤ rho_0) (hb : 0 ≤ beta) (hd : 0 ≤ delta_x) (hg : g1 ≤ g2) :
    lattice_density_eq4 rho_0 beta g1 delta_x c rho_ceil ≤
    lattice_density_eq4 rho_0 beta g2 delta_x c rho_ceil := by
  unfold lattice_density_eq4
  refine min_le_min ?_ le_rfl
  have hdx : 0 ≤ delta_x / c ^ 2 := div_nonneg hd (sq_nonneg c)
  have h1 : beta * g1 ≤ beta * g2 := mul_le_mul_of_nonneg_left hg hb
  have h2 : beta * g1 * (delta_x / c ^ 2) ≤ beta * g2 * (delta_x / c ^ 2) :=
    mul_le_mul_of_nonneg_right h1 hdx
  have h3 : 1 + beta * g1 * (delta_x / c ^ 2) ≤ 1 + beta * g2 * (delta_x / c ^ 2) := by
    linarith
  exact mul_le_mul_of_nonneg_left h3 hr

/-- Physical field monotonicity: stress-form lattice density is monotone nondecreasing in `norm_Sigma`. -/
theorem lattice_stress_monotone_in_stress
    (rho_base tau_step kappa_G delta_x ell_xel rho_ceil s1 s2 : ℝ)
    (hr : 0 ≤ rho_base) (ht : 0 ≤ tau_step) (hk : 0 < kappa_G)
    (hd : 0 ≤ delta_x) (hl : 0 < ell_xel) (hs : s1 ≤ s2) :
    lattice_density_stress rho_base s1 tau_step kappa_G delta_x ell_xel rho_ceil ≤
    lattice_density_stress rho_base s2 tau_step kappa_G delta_x ell_xel rho_ceil := by
  unfold lattice_density_stress
  refine min_le_min ?_ le_rfl
  have h1 : s1 * tau_step ≤ s2 * tau_step := mul_le_mul_of_nonneg_right hs ht
  have h2 : (s1 * tau_step) / kappa_G ≤ (s2 * tau_step) / kappa_G :=
    div_le_div_of_nonneg_right h1 hk.le
  have hdx : 0 ≤ delta_x / ell_xel := div_nonneg hd hl.le
  have h3 : ((s1 * tau_step) / kappa_G) * (delta_x / ell_xel) ≤
      ((s2 * tau_step) / kappa_G) * (delta_x / ell_xel) :=
    mul_le_mul_of_nonneg_right h2 hdx
  have h4 : 1 + ((s1 * tau_step) / kappa_G) * (delta_x / ell_xel) ≤
      1 + ((s2 * tau_step) / kappa_G) * (delta_x / ell_xel) := by linarith
  exact mul_le_mul_of_nonneg_left h4 hr

/-- CSV V3.2d bounded effective quantum-volumetric xel metric (Eq. 11). -/
noncomputable def v_eff (V_0 C_vol ell_xel ell_P rho_lat rho_0 rho_ceil : ℝ) : ℝ :=
  V_0 / (1 + C_vol * (ell_xel / ell_P) * Real.sqrt ((rho_lat - rho_0) / rho_ceil))

/-- Effective xel volume remains strictly positive and bounded above by `V_0` across all densities. -/
theorem v_eff_bounds
    (V_0 C_vol ell_xel ell_P rho_lat rho_0 rho_ceil : ℝ)
    (hV : 0 < V_0) (hC : 0 ≤ C_vol) (hlx : 0 ≤ ell_xel) (hlP : 0 < ell_P) :
    0 < v_eff V_0 C_vol ell_xel ell_P rho_lat rho_0 rho_ceil ∧
    v_eff V_0 C_vol ell_xel ell_P rho_lat rho_0 rho_ceil ≤ V_0 := by
  unfold v_eff
  have hterm : 0 ≤ C_vol * (ell_xel / ell_P) * Real.sqrt ((rho_lat - rho_0) / rho_ceil) := by
    positivity
  have hden_ge1 : 1 ≤ 1 + C_vol * (ell_xel / ell_P) * Real.sqrt ((rho_lat - rho_0) / rho_ceil) := by
    linarith
  have hden_pos : 0 < 1 + C_vol * (ell_xel / ell_P) * Real.sqrt ((rho_lat - rho_0) / rho_ceil) := by
    linarith
  constructor
  · exact div_pos hV hden_pos
  · exact div_le_self hV.le hden_ge1

/-- Legacy non-monotone saturating form superseded by the hard-ceiling formulation. -/
noncomputable def old_saturating (T b : ℝ) : ℝ :=
  b / (1 + (b / T) ^ 2)

/-- The legacy saturating form violates monotonicity past the threshold parameter `T`. -/
theorem old_not_monotone :
    ¬ (∀ a b : ℝ, 0 ≤ a → a ≤ b → old_saturating 1 a ≤ old_saturating 1 b) := by
  intro h
  have key := h 1 10 (by norm_num) (by norm_num)
  have h1 : old_saturating 1 1 = 1 / 2 := by
    unfold old_saturating
    norm_num
  have h10 : old_saturating 1 10 = 10 / 101 := by
    unfold old_saturating
    norm_num
  rw [h1, h10] at key
  norm_num at key

end CSV.Framework
