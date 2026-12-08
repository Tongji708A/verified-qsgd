import Mathlib.Data.Rat.Defs
import Mathlib.Tactic.NormNum

namespace VerifiedQSGD.QSGDSoundnessExtractor

/-- The coordinate `1 / 3` lies strictly below the nearest-rounding threshold `1 / 2`. -/
lemma one_third_is_strictly_below_half : (1 / 3 : ℚ) < 1 / 2 := by
  norm_num

/-- Rounding `1 / 3` down to `0` changes the coordinate. -/
lemma zero_differs_from_one_third : (0 : ℚ) ≠ 1 / 3 := by
  norm_num

/-- NeurIPS 2017 counterexample: deterministic nearest rounding sends a
sub-half signal to zero, while the stochastic two-point mean stays at `1 / 3`. -/
theorem deterministic_nearest_rounding_collapses_sub_half_signal_to_zero :
    (1 / 3 : ℚ) < 1 / 2 ∧ (0 : ℚ) ≠ 1 / 3 ∧ (2 / 3 : ℚ) * 0 + (1 / 3) * 1 = 1 / 3 := by
  norm_num

end VerifiedQSGD.QSGDSoundnessExtractor
