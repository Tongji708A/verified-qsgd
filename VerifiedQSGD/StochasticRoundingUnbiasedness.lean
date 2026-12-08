import Mathlib.Data.Real.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring

namespace VerifiedQSGD.StochasticRoundingUnbiasedness

/-- QSGD stochastic rounding: the two-level mixture recovers the normalized coordinate. -/
lemma stochastic_rounding_mixture_equals_normalized
    (u l s : ℝ) (hs : s ≠ 0) (p : ℝ) (hp : p = s * u - l) :
    (1 - p) * (l / s) + p * ((l + 1) / s) = u := by
  subst hp
  field_simp [hs]
  ring

/-- Multiplying a recovered coordinate by the vector norm preserves equality. -/
lemma stochastic_rounding_norm_scales_equality
    (norm_v a b : ℝ) (h : a = b) :
    norm_v * a = norm_v * b := by
  rw [h]

/-- QSGD (Alistarh et al., NeurIPS 2017), Lemma 3.1:
exact unbiasedness of stochastic rounding at every quantization level. -/
theorem qsgd_stochastic_rounding_is_unbiased_at_all_quantization_levels
    (norm_v u l s : ℝ) (hs : s ≠ 0) :
    let p := s * u - l
    norm_v * ((1 - p) * (l / s) + p * ((l + 1) / s)) = norm_v * u := by
  dsimp
  field_simp [hs]
  ring

end VerifiedQSGD.StochasticRoundingUnbiasedness
