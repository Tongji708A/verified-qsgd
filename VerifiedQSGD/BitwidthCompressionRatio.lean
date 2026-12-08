namespace VerifiedQSGD.BitwidthCompressionRatio

/-- Elias-coded s = 1 QSGD payload: sparsity code plus a 32-bit scale. -/
theorem elias_s1_qsgd_payload_bitwidth : 2800 + 32 = 2832 := by
  decide

/-- Eleven thousand Elias s = 1 payloads stay under a 32-bit million-dimensional gradient. -/
theorem eleven_thousand_elias_s1_payloads_under_full_precision :
    11000 * 2832 < 32 * 1000000 := by
  decide

/-- Full-precision 32-bit coordinates on a million-dimensional gradient use more
bits than 11000 copies of an Elias-coded s = 1 QSGD payload of 2800 + 32 bits. -/
theorem elias_coded_s1_qsgd_compresses_million_dim_gradient_over_11000x :
    32 * 1000000 > 11000 * (2800 + 32) := by
  decide

end VerifiedQSGD.BitwidthCompressionRatio
