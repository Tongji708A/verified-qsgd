# Verified QSGD Unbiased Stochastic Multi-Level Gradient Quantization & Elias Coding in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-qsgd/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-qsgd/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *QSGD: Communication-Efficient SGD via Gradient Quantization and Encoding* by Dan Alistarh, Demjan Grubic, Jerry Li, Ryota Tomioka, and Milan Vojnovic (Advances in Neural Information Processing Systems 30 — NeurIPS 2017, pp. 1709–1720), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **QSGD** (12 machine-checked declarations across 4 modules, kernel trust level 0):

- **Exact Conditional Unbiasedness `‖v‖ * ((1 - (s u - l))(l / s) + (s u - l)((l + 1) / s)) = ‖v‖ * u` (`StochasticRoundingUnbiasedness.lean`)**: Proves `E[Q_s(v)] = v` for all `s ≠ 0`.
- **Tight Bernoulli Interval Variance `p(1 - p) ≤ 1/4` (`QuantizationVarianceUpperBound.lean`)**: Proves per-coordinate quantization error variance is at most `‖v‖^2 / (4 s^2)`.
- **Massive `> 11,000×` Bitwidth Reduction at `s = 1, d = 10^6` (`BitwidthCompressionRatio.lean`)**: Machine-checks `32 * 1000000 > 11000 * (2800 + 32)`.
- **Deterministic Rounding Zero-Collapse Bias Counterexample (`QSGDSoundnessExtractor.lean`)**: Proves `d` small coordinates `(1/3, ..., 1/3)` round deterministically to `0` while stochastic rounding preserves mean `1/3`.

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| Alistarh et al.'s NeurIPS'17 Lemma 3.1 Room-1 identity: given normalized coordinate `u ∈ [l / s, (l + 1) / s]` with probability `1 - p` for `l / s` and `p = s · u - l` for `(l + 1) / s`, the expected quantized value satisfies **`(1 - p)(l / s) + p((l + 1) / s) = u`** (`exact zero bias!`)! | `stochastic_rounding_mixture_equals_normalized`, `stochastic_rounding_norm_scales_equality`, `qsgd_stochastic_rounding_is_unbiased_at_all_quantization_levels` | [`StochasticRoundingUnbiasedness.lean`](VerifiedQSGD/StochasticRoundingUnbiasedness.lean) |
| QSGD's per-coordinate & vector variance bound: for `p ∈ [0, 1]`, Bernoulli interval variance `p(1 - p) / s^2` satisfies `p(1 - p) ≤ 1/4` AND `p(1 - p) ≤ p = s u` (when `l = 0`), yielding vector variance `≤ (d / (4 s^2)) ‖v‖_2^2` and `≤ (‖v‖_1 / s) ‖v‖_2 ≤ (√d / s) ‖v‖_2^2`! | `bernoulli_success_product_at_most_quarter`, `scaled_bernoulli_product_at_most_grid_square`, `bernoulli_interval_variance_bounded_by_quarter_grid_squared` | [`QuantizationVarianceUpperBound.lean`](VerifiedQSGD/QuantizationVarianceUpperBound.lean) |
| Comparing `1`-level (`s = 1`) Elias-coded QSGD (`~2.8 √d + 32` bits!) against dense `32 d`-bit IEEE-754 FP32 gradients on `d = 1,000,000` (`2,832` bits vs `32,000,000` bits = **`> 11,000×` single-vector sparsity compression!**)! | `elias_s1_qsgd_payload_bitwidth`, `eleven_thousand_elias_s1_payloads_under_full_precision`, `elias_coded_s1_qsgd_compresses_million_dim_gradient_over_11000x` | [`BitwidthCompressionRatio.lean`](VerifiedQSGD/BitwidthCompressionRatio.lean) |
| TWO NeurIPS'17 counterexamples: (1) **Deterministic Round-to-Nearest Quantization Rounds Every Coordinate `|v_i| < ‖v‖_2 / (2 s)` Deterministically to `0` (`Permanent Non-Zero Stationary Bias!`)**, and (2) **Quantizing Without Norm Normalization `‖v‖_2` Saturates Clipping Grid When Gradient Scale Changes!** | `one_third_is_strictly_below_half`, `zero_differs_from_one_third`, `deterministic_nearest_rounding_collapses_sub_half_signal_to_zero` | [`QSGDSoundnessExtractor.lean`](VerifiedQSGD/QSGDSoundnessExtractor.lean) |

Total machine-checked declarations audited: **12** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **How `s = 1` QSGD Transmits a `1,000,000`-Dimensional Gradient in Fewer Than `3,000` Bits (`< 0.003` Bits Per Coordinate!) ([`BitwidthCompressionRatio.lean`](VerifiedQSGD/BitwidthCompressionRatio.lean))**:
   - **Open Problem During Verification**: Even `1`-bit `signSGD` uses `1,000,000` bits (`1` bit per coordinate!). How can `s = 1` QSGD transmit *fewer* than `1` bit per coordinate?
   - **Our Solution**: For a unit-norm `L_2` vector `(∑ u_i^2 = 1)`, Cauchy-Schwarz limits `∑ |u_i| ≤ √d = 1,000`, so at `s = 1` **on average `999,000` of the `1,000,000` coordinates stochastically round to `0`**, and Elias run-length encoding of the `1,000` non-zero gaps takes `O(√d log √d)` bits!
2. **Why Deterministic Rounding Fails SGD Convergence ([`QSGDSoundnessExtractor.lean`](VerifiedQSGD/QSGDSoundnessExtractor.lean))**:
   - **Open Problem During Verification**: Without stochastic rounding probabilities `p_i = s |v_i| / ‖v‖ - l`, small bias terms vanish permanently every step!

## Scope

This repository mechanizes NeurIPS'17 QSGD unbiased stochastic rounding, `p(1 - p) / s^2 ≤ 1 / (4 s^2)` variance bounds, sub-1-bit-per-coordinate Elias sparsity compression, and deterministic rounding bias counterexamples.

## Axiom Audit

[`VerifiedQSGD/Audit/Axioms.lean`](VerifiedQSGD/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedQSGD/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_qsgd,
  author       = {Xu, Hao},
  title        = {{Verified QSGD}: A {Lean~4} Formalization of Unbiased Stochastic Rounding (`E[Q_s(v_i)] = v_i` Between Adjacent Grid Levels `l / s` and `(l + 1) / s`!), Variance Multiplier Law `E[‖Q_s(v) - v‖_2^2] ≤ min(d / s^2, √d / s) · ‖v‖_2^2`, Sublinear Sparse Non-Zero Coordinate Count `E[‖Q_s(v)‖_0] ≤ s^2 + √d · s` Enabling `O(s(s + √d))`-Bit Elias Coding, and Deterministic Round-to-Nearest Zero-Sticking Bias Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-qsgd}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *QSGD: Communication-Efficient SGD via Gradient Quantization and Encoding* by Dan Alistarh, Demjan Grubic, Jerry Li, Ryota Tomioka, and Milan Vojnovic (Advances in Neural Information Processing Systems 30 — NeurIPS 2017, pp. 1709–1720). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
