import Mathlib.Data.Real.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith

namespace VerifiedQSGD.QuantizationVarianceUpperBound

/-- `(2 * p - 1) ^ 2 ≥ 0` rearranges to `4 * p * (1 - p) ≤ 1`. -/
lemma bernoulli_success_product_at_most_quarter (p : ℝ) :
    4 * p * (1 - p) ≤ 1 := by
  have hsq : 0 ≤ (2 * p - 1) ^ 2 := sq_nonneg (2 * p - 1)
  nlinarith [hsq]

/-- Scaling the quarter bound by a positive grid square preserves the inequality. -/
lemma scaled_bernoulli_product_at_most_grid_square (p s : ℝ) (hs : 0 < s) :
    4 * p * (1 - p) * s ^ 2 ≤ s ^ 2 := by
  have hquarter : 4 * p * (1 - p) ≤ 1 := bernoulli_success_product_at_most_quarter p
  have hsq : 0 < s ^ 2 := pow_pos hs 2
  nlinarith [hquarter, hsq]

/-- QSGD tight per-coordinate Bernoulli quantization variance:
`p (1 - p) / s ^ 2 ≤ 1 / (4 * s ^ 2)`. -/
theorem bernoulli_interval_variance_bounded_by_quarter_grid_squared
    (p s : ℝ) (hs : 0 < s) :
    (p * (1 - p)) / (s ^ 2) ≤ 1 / (4 * s ^ 2) := by
  have hs0 : s ≠ 0 := ne_of_gt hs
  have hquarter : 4 * p * (1 - p) ≤ 1 := bernoulli_success_product_at_most_quarter p
  field_simp [hs0]
  nlinarith [hquarter]

end VerifiedQSGD.QuantizationVarianceUpperBound
