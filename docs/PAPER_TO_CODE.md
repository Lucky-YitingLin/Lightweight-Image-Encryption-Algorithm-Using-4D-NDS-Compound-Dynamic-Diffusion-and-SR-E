# Paper-to-Code Mapping

This document is the primary traceability map between the supplied paper and the reconstructed implementation.

| Paper content | Equations / figures | Code module | Experiment / validation |
|---|---|---|---|
| Fixed 4D-NDS matrix | Eq. (2) | `src/chaos/nds4_matrix.m` | `tests/test_chaos_core.m` |
| Anti-controller and 4D recurrence | Eq. (3)-(6) | `src/chaos/nds4_step.m`, `nds4_generate.m` | `experiments/reproduce_chaos_figures.m` |
| PLCS SHA-256 processing | Eq. (7)-(9) | `derive_plcs_parameters.m`, `derive_plcs_from_digest.m`, `sha256_bytes.m` | exercised by every encryption test |
| Dynamic permutation | Eq. (10)-(11) | `dynamic_permute.m`, `inverse_dynamic_permute.m` | `tests/test_round_trip.m` |
| `Kd1`, `Kd2` generation | Eq. (12) | `generate_key_material.m` | `tests/test_key_material.m` |
| Dynamic bitwise diffusion | Eq. (13)-(14) | `dynamic_bitwise_diffuse.m`, `inverse_dynamic_bitwise_diffuse.m` | `tests/test_round_trip.m` |
| `Da`, `Db`, `Dc`, `Dd` generation | Eq. (15)-(16) | `generate_key_material.m`, `chaotic_to_byte.m` | `tests/test_key_material.m` |
| Horizontal modular diffusion | Eq. (17) | `row_column_diffuse.m`, `inverse_row_column_diffuse.m` | `tests/test_round_trip.m` |
| Vertical modular diffusion (paper-described row-column stage) | Eq. (18), corrected dependency | same as above | `tests/test_round_trip.m` |
| Final XOR confusion | Eq. (19) | `xor_confuse.m` | round-trip tests |
| Complete flow: permutation → diffusion → diffusion → confusion | Figure 2 | `encrypt_4d_ndtd.m`, `decrypt_4d_ndtd.m` | `examples/run_round_trip_demo.m` |
| Phase-space visualization | Figure 1 | `nds4_generate.m` | `reproduce_chaos_figures.m` |
| Lyapunov exponents | Figure 3 | `nds4_jacobian.m`, `lyapunov_spectrum_4d_nds.m` | `reproduce_chaos_figures.m` |
| Bifurcation vs. epsilon | Figure 4 | `nds4_step.m` | `reproduce_chaos_figures.m` |
| Gottwald-Melbourne 0-1 test | Figure 5 | `zero_one_test.m` | `reproduce_chaos_figures.m` |
| NPCR / UACI | Eq. (20), Tables 1-2, Figure 9 | `npcr_uaci.m` | `reproduce_plaintext_sensitivity.m` |
| Histogram | Figure 6 | MATLAB histogram logic | `reproduce_security_metrics.m` |
| Adjacent-pixel correlation | Eq. (21), Figure 7 | `adjacent_correlation.m` | `reproduce_security_metrics.m` |
| Information entropy | Eq. (22), Table 3 | `information_entropy_uint8.m` | `reproduce_security_metrics.m` |
| Key sensitivity | Figure 8 | `nds4_generate.m` | `reproduce_key_sensitivity.m` |
| Key-space statement | Table 4 / Section IV-E | `key_space_estimate.m`, `paper_reference_values.m` | documentation/reference only |
| Cropping robustness | Figure 10 | `apply_cropping_attack.m` | `reproduce_robustness.m` |
| Salt-and-pepper robustness | Figure 11 | `add_salt_pepper_noise.m` | `reproduce_robustness.m` |
| Local efficiency measurement | Experimental environment discussion | `benchmark_encryption.m` | local-only measurement; no paper timing baseline |

## Full encryption call graph

```text
plaintext uint8 image
  └─ derive_plcs_parameters
      ├─ sha256_bytes
      └─ derive_plcs_from_digest       [Eq. 7-9]
  └─ generate_key_material
      ├─ nds4_generate                 [Eq. 2-6]
      ├─ Kpr/Kpc                       [Eq. 10]
      ├─ Kd1/Kd2                       [Eq. 12]
      ├─ Da/Db/Dc/Dd                   [Eq. 15-16]
      └─ Kc                            [Eq. 19]
  └─ dynamic_permute                   [Eq. 11]
  └─ dynamic_bitwise_diffuse           [Eq. 13-14, reconstructed]
  └─ row_column_diffuse                [Eq. 17-18, Eq. 18 dependency corrected]
  └─ xor_confuse                       [Eq. 19]
  └─ ciphertext
```

Decryption applies the exact inverse in reverse order. The inverse is a repository addition derived from the reconstructed forward transform because the paper does not publish a standalone decryption algorithm.
