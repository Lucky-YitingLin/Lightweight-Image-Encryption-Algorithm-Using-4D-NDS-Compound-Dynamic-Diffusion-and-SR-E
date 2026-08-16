# Experiment Reproduction Guide

## Environment

The paper reports MATLAB R2022b, 64-bit Windows 11, an AMD Ryzen 7-7745HX processor with integrated Radeon Graphics, and 16 GB RAM. The reconstructed project is written for MATLAB and avoids optional toolboxes in the cipher/metric core. Exact runtime and floating-point traces can vary across releases and machines.

This execution environment did not contain MATLAB or GNU Octave, so the repository was statically checked here but MATLAB runtime execution was not falsely claimed. Run `run_tests` first on your machine.

## Quick validation

```matlab
cd('/path/to/4D-NDTD-reproduction');
setup;
run_tests;
run_round_trip_demo;
```

## Unified experiment entry point

```matlab
setup;
summary = run_all_experiments(false);   % reduced chaos settings for a practical first run
```

Use `true` for the larger dynamical-analysis settings bundled by this reproduction:

```matlab
summary = run_all_experiments(true);
```

These finite-run settings are repository choices when the paper does not specify exact counts.

## 1. 4D-NDS dynamical analysis

```matlab
results = reproduce_chaos_figures('results/chaos', false);
```

Outputs include phase projections, a QR-based Lyapunov spectrum, an epsilon bifurcation scan at `sigma=1`, and a Gottwald-Melbourne 0-1 trajectory.

The paper reports Lyapunov exponents `[1.1029, 0.9655, 0.7720, 0.4469]`. Finite-run estimates should be compared qualitatively/numerically rather than forced to equal those constants.

## 2. Statistical properties

With a user-supplied test image:

```matlab
results = reproduce_security_metrics('data/input/Peppers.png', 'results/peppers_metrics');
```

The script verifies exact round-trip recovery first, then computes ciphertext entropy and horizontal/vertical/diagonal adjacent-pixel correlation and writes histogram/correlation plots.

Reported paper entropy values for 512x512 named images are:

| Image | Paper entropy |
|---|---:|
| Baboon | 7.9993 |
| Peppers | 7.9993 |
| Couple | 7.9994 |
| Boat | 7.9993 |

Do not treat a mismatch as an implementation failure until the exact input image bytes, preprocessing, chaotic-sequence settings, and ambiguous-equation interpretation are aligned.

## 3. Plaintext sensitivity / differential analysis

```matlab
results = reproduce_plaintext_sensitivity('data/input/Peppers.png', ...
    'results/peppers_sensitivity', 50);
```

Each trial increments one random plaintext pixel by 1 modulo 256, encrypts the modified image, and computes NPCR/UACI against the baseline ciphertext.

Paper reference values include:

| Image | NPCR (%) | UACI (%) |
|---|---:|---:|
| Baboon | 99.6047 | 33.5251 |
| Male | 99.6147 | 33.4064 |
| Couple | 99.9109 | 33.4611 |

## 4. Key / initial-condition sensitivity

```matlab
results = reproduce_key_sensitivity('results/key_sensitivity');
```

This follows the paper's Figure 8 concept by perturbing the first initial state by `10^-17` and plotting the resulting `x1` trajectories. IEEE double-precision rounding can influence the exact effective perturbation.

## 5. Robustness experiments

```matlab
results = reproduce_robustness('data/input/Peppers.png', 'results/peppers_robustness');
```

The script generates three cropping examples corresponding qualitatively to the Figure 10 caption (12.5%, 12.5%, 25%) and salt-and-pepper examples at 1%, 5%, and 10% as in Figure 11. Exact crop coordinates are not stated in the paper, so the repository uses deterministic geometries documented in `apply_cropping_attack.m`.

The internal bitwise seed consistency check is disabled only for these deliberately corrupted ciphertexts so that a degraded image can be recovered and inspected. This check is not message authentication.

## 6. Local benchmark

```matlab
results = benchmark_encryption(256, 3, 'results/benchmark');
```

This reports wall-clock measurements for the current machine. The supplied paper gives a hardware/software environment but no timing table, so local measurements are **not** described as paper reproduction numbers.

## Data caveat

The paper names several standard images but the supplied materials do not include exact benchmark files or checksums. See `data/README.md`. The no-argument experiment paths use generated deterministic images only for pipeline validation and must not be compared as though they were the paper's named-image results.
