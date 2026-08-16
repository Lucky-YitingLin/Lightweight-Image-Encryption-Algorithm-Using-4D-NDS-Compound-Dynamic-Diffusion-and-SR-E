# 4D-NDTD Image Encryption — Paper-Derived Reproduction

MATLAB reconstruction and reproducibility package for the paper **“Lightweight Image Encryption Algorithm Using 4D-NDS: Compound Dynamic Diffusion and Single-Round Efficiency”** (IEEE Access, 2025, DOI: `10.1109/ACCESS.2025.3560686`).

> **Reproduction status.** The materials supplied for this project contained the paper PDF but **no original source code, experiment scripts, benchmark images, or saved result files**. The executable files in this repository are therefore a **paper-derived reconstruction**, not a cleaned copy of an author repository. Where the paper is operationally ambiguous or contains apparent typesetting inconsistencies, the compatibility decision is isolated and documented rather than silently guessed.

Chinese documentation: [README_zh-CN.md](README_zh-CN.md)

## Overview

The paper proposes a grayscale image-encryption architecture based on a four-dimensional non-degenerate discrete hyperchaotic system (4D-NDS), plaintext-associated SHA-256 parameter perturbation, dynamic row/column permutation, a single-round composite dynamic diffusion mechanism, and a final XOR confusion operation.

The reconstructed encryption pipeline follows the paper's Figure 2 ordering:

```text
plaintext image
  ├─ SHA-256 -> PLCS -> adjusted 4D-NDS parameters
  │                    └─ x1, x2, x3, x4 chaotic sequences
  │                        └─ Kpr, Kpc, Kd1, Kd2, Da, Db, Dc, Dd, Kc
  └─ dynamic permutation                 Eq. (10)-(11)
      └─ dynamic bitwise diffusion       Eq. (12)-(14)
          └─ row-column dynamic diffusion Eq. (15)-(18)
              └─ lightweight XOR confusion Eq. (19)
                  └─ ciphertext image
```

The paper describes this as **permutation → diffusion → diffusion → confusion**.

### Important scope clarification: no DNA module

The proposed 4D-NDTD method in this paper does **not** use DNA encoding or DNA arithmetic. DNA-based techniques appear only in the related-work discussion of other image ciphers. This repository intentionally does not add a DNA module, because doing so would change the method being reproduced.

## Paper information

- **Title:** Lightweight Image Encryption Algorithm Using 4D-NDS: Compound Dynamic Diffusion and Single-Round Efficiency
- **Authors:** Yunlong Liao, Yiting Lin, Qiutong Li, Zheng Xing, Xiaochen Yuan
- **Venue:** IEEE Access, Volume 13, 2025
- **DOI:** `10.1109/ACCESS.2025.3560686`
- **Paper file:** `paper/Lightweight_Image_Encryption_Algorithm_Using_4D-NDS_Compound_Dynamic_Diffusion_and_Single-Round_Efficiency.pdf`
- **Article license stated by the paper:** Creative Commons Attribution 4.0

## Repository layout

```text
4D-NDTD-reproduction/
├── README.md                       # English project documentation
├── README_zh-CN.md                 # Chinese project documentation
├── LICENSE                         # Apache-2.0 for reconstructed source code
├── CITATION.cff                    # Citation metadata for paper/software use
├── CONTRIBUTING.md
├── SECURITY.md
├── CHANGELOG.md
├── setup.m                         # Adds project folders to the MATLAB path
├── run_tests.m                     # Dependency-free regression-test runner
├── config/
│   └── default_config.m            # Paper parameters + explicit reconstruction choices
├── src/
│   ├── chaos/                      # 4D-NDS, PLCS, key-material generation, chaos tests
│   ├── cipher/                     # permutation, diffusion, XOR, encrypt/decrypt
│   ├── analysis/                   # entropy, correlation, NPCR/UACI, robustness helpers
│   └── util/                       # SHA-256, byte conversion, image/path helpers
├── examples/
│   ├── run_round_trip_demo.m
│   └── run_encrypt_decrypt_file.m
├── experiments/
│   ├── reproduce_chaos_figures.m
│   ├── reproduce_security_metrics.m
│   ├── reproduce_plaintext_sensitivity.m
│   ├── reproduce_key_sensitivity.m
│   ├── reproduce_robustness.m
│   ├── benchmark_encryption.m
│   └── run_all_experiments.m
├── tests/
│   ├── test_chaos_core.m
│   ├── test_modular_arithmetic.m
│   ├── test_key_material.m
│   ├── test_known_vector.m
│   ├── test_round_trip.m
│   └── test_metrics.m
├── docs/
│   ├── PROJECT_AUDIT.md            # supplied-material audit and code classification
│   ├── PAPER_SUMMARY.md            # algorithm/experiment summary
│   ├── PAPER_TO_CODE.md            # section/equation -> module -> experiment map
│   ├── IMPLEMENTATION_NOTES.md     # every non-literal reconstruction decision
│   └── EXPERIMENTS.md              # detailed reproduction guide
├── data/
│   ├── README.md
│   └── input/                      # user-provided benchmark images (gitignored)
├── results/                         # generated outputs (gitignored)
│   └── README.md
└── paper/
    ├── README.md
    └── Lightweight_Image_Encryption_Algorithm_Using_4D-NDS_...pdf
```

## Paper-to-code traceability

The complete mapping is in [`docs/PAPER_TO_CODE.md`](docs/PAPER_TO_CODE.md). The main correspondence is:

| Paper component | Paper location | Implementation |
|---|---|---|
| 4D-NDS matrix and recurrence | Eq. (2)-(6) | `src/chaos/nds4_matrix.m`, `nds4_step.m`, `nds4_generate.m` |
| Plaintext-related chaotic system (PLCS) | Eq. (7)-(9) | `derive_plcs_parameters.m`, `derive_plcs_from_digest.m` |
| Dynamic permutation | Eq. (10)-(11) | `dynamic_permute.m`, `inverse_dynamic_permute.m` |
| Bitwise diffusion streams and recurrence | Eq. (12)-(14) | `generate_key_material.m`, `dynamic_bitwise_diffuse.m`, inverse |
| Row-column diffusion matrices | Eq. (15)-(16) | `generate_key_material.m` |
| Composite modular diffusion | Eq. (17)-(18) | `row_column_diffuse.m`, `inverse_row_column_diffuse.m` |
| Final XOR confusion | Eq. (19) | `xor_confuse.m` |
| Full cipher | Figure 2 / Section III | `encrypt_4d_ndtd.m`, `decrypt_4d_ndtd.m` |
| NPCR/UACI | Eq. (20) | `src/analysis/npcr_uaci.m` |
| Pixel correlation | Eq. (21) | `src/analysis/adjacent_correlation.m` |
| Information entropy | Eq. (22) | `src/analysis/information_entropy_uint8.m` |
| Dynamical analysis | Figures 1, 3-5 | `experiments/reproduce_chaos_figures.m` |
| Key/plaintext sensitivity | Figures 8-9 | dedicated experiment scripts |
| Cropping/noise robustness | Figures 10-11 | `reproduce_robustness.m` + attack helpers |

## Reconstructed algorithm details

### 1. 4D-NDS

`src/chaos/nds4_step.m` implements the paper's fixed matrix and bounded nonlinear anti-controller. The base demonstration parameters are:

```matlab
x0      = [0.1; 0.2; 0.3; 0.4];
sigma   = 1.0;
epsilon = 1.0;
```

The paper reports Lyapunov exponents approximately:

```text
[1.1029, 0.9655, 0.7720, 0.4469]
```

The repository includes an analytical Jacobian and QR-based Lyapunov estimator for an independent numerical check.

### 2. Plaintext-associated parameters (PLCS)

The plaintext image is SHA-256 hashed. The digest is treated as 32 bytes and grouped in fours to form eight normalized `n_i` values. The displayed Eq. (9) then perturbs the four initial states, `sigma`, and `epsilon` with `n1..n6`.

The paper does not define image-byte serialization for hashing; this reproduction uses MATLAB column-major `plaintext(:)` and documents that choice because it affects the generated cipher stream.

### 3. Dynamic permutation

The paper sorts two `x1` subsequences and then uses the result as `circshift` controls. Because the sorted chaotic **values** are non-integer and cannot directly be MATLAB shift amounts, this reconstruction uses the **sort indices** as deterministic integer controls. This is explicitly labeled a paper-derived executability correction.

### 4. Single-round composite dynamic diffusion

The first part uses `Kd1` and `Kd2` derived from `x2`. Eq. (13)-(14) is not a complete executable recurrence as printed, so `paper-reconstruction-v1` uses the minimal sequential interpretation documented in [`docs/IMPLEMENTATION_NOTES.md`](docs/IMPLEMENTATION_NOTES.md). A one-byte seed is returned in the decryption context so the derived inverse is exact.

The second part performs modular horizontal and vertical diffusion with `Da`, `Db`, `Dc`, and `Dd`. Odd `Da`/`Dc` values are retained so multiplication is invertible modulo 256. The apparent variable-name errors in Eq. (16) are corrected, and the second-pass dependency in Eq. (18) is interpreted vertically (`i-1,j`) because the printed `i,j-1` is inconsistent with the stated row-column process and invalid at `j=1`.

### 5. XOR confusion

The final `Kc` byte matrix is generated from `x4` using the paper's `10^5` scaling and XORed with the composite-diffusion output.

### 6. Decryption

The paper does not provide a standalone inverse procedure or a key-transport rule for the plaintext-dependent hash. `decrypt_4d_ndtd.m` therefore implements the mathematical inverse of the documented reconstruction. `encrypt_4d_ndtd.m` returns an explicit context containing:

- SHA-256 digest needed to regenerate PLCS material;
- one-byte reconstructed bitwise-diffusion seed;
- image dimensions;
- reconstruction-version identifier.

This context is reproducibility metadata, **not** a standardized secure key container or authenticated-encryption protocol.

## Requirements

### Recommended environment

To match the paper as closely as practical:

- **MATLAB R2022b** (the release stated in the paper) or a compatible later MATLAB release;
- a platform capable of standard MATLAB image I/O and Java SHA-256 support.

The cipher and metric implementation intentionally avoids optional MATLAB toolboxes. The original paper reports Windows 11, AMD Ryzen 7-7745HX integrated Radeon Graphics, and 16 GB RAM, but identical hardware is not required for functional reproduction.

GNU Octave compatibility is best-effort only and was **not runtime-verified** in the environment used to assemble this repository. The core SHA-256 helper includes an Octave fallback, but MATLAB remains the reference runtime for this project.

No `requirements.txt`, Conda environment, or `pyproject.toml` is included because Python is not required to run the reconstructed algorithm.

## Installation

Clone or download the repository, open MATLAB, and run:

```matlab
cd('/path/to/4D-NDTD-reproduction');
setup;
```

`setup.m` only adds repository-relative folders for the current MATLAB session; it does not install global paths or depend on hard-coded absolute locations.

## Quick start

### Self-contained round trip

```matlab
setup;
result = run_round_trip_demo();
```

The demo generates a deterministic grayscale test pattern, encrypts it, decrypts it, asserts exact byte-for-byte recovery, and writes:

```text
results/demo/plaintext.png
results/demo/ciphertext.png
results/demo/recovered.png
results/demo/decryption_context.mat
```

### Encrypt and decrypt your own image

```matlab
setup;
result = run_encrypt_decrypt_file( ...
    'data/input/Peppers.png', ...
    'results/peppers_demo');
```

RGB input is converted to one `uint8` grayscale plane as an I/O adaptation. The repository does not invent a color-channel version of the paper's cipher.

### Direct API use

```matlab
setup;
cfg = default_config();
plain = uint8(imread('data/input/example.png'));
plain = to_grayscale_uint8(plain);

[cipher, context, trace] = encrypt_4d_ndtd(plain, cfg);
recovered = decrypt_4d_ndtd(cipher, context, cfg);
assert(isequal(plain, recovered));
```

`trace` contains intermediate values for audit/experiments and should not be treated as production output.

## Input data preparation

The paper names standard grayscale images including Baboon, Male, Couple, Peppers, and Boat, but the supplied materials do not include authoritative benchmark files, URLs, file hashes, or exact encodings. This repository therefore does not substitute look-alike images or redistribute third-party datasets.

Place legally obtained test images under `data/input/` or pass any accessible image path to an experiment. See [`data/README.md`](data/README.md).

When an experiment is called without an input path, it uses a deterministic generated image only for pipeline verification. Metrics from that image are **not** presented as published-paper reproduction values.

## Reproducing the experiments

Detailed instructions are in [`docs/EXPERIMENTS.md`](docs/EXPERIMENTS.md).

### Unified entry point

```matlab
setup;
summary = run_all_experiments(false);
```

`false` uses reduced finite-sample settings for the chaos plots. For the larger bundled settings:

```matlab
summary = run_all_experiments(true);
```

### 4D-NDS dynamical analyses

```matlab
results = reproduce_chaos_figures('results/chaos', false);
```

Produces phase projections, a Lyapunov spectrum, an epsilon bifurcation scan at `sigma=1`, and a Gottwald-Melbourne 0-1 trajectory.

### Histogram, correlation, and entropy

```matlab
results = reproduce_security_metrics( ...
    'data/input/Peppers.png', ...
    'results/peppers_metrics');
```

### Plaintext sensitivity / NPCR / UACI

The paper changes one random plaintext pixel by 1 and compares the resulting ciphertexts. To reproduce 50 trials:

```matlab
results = reproduce_plaintext_sensitivity( ...
    'data/input/Peppers.png', ...
    'results/peppers_sensitivity', ...
    50);
```

### Key sensitivity

```matlab
results = reproduce_key_sensitivity('results/key_sensitivity');
```

This follows the paper's `10^-17` initial-condition perturbation experiment.

### Cropping and salt-and-pepper robustness

```matlab
results = reproduce_robustness( ...
    'data/input/Peppers.png', ...
    'results/peppers_robustness');
```

The script includes cropping ratios corresponding to the Figure 10 caption and noise densities of 1%, 5%, and 10% corresponding to Figure 11. Exact crop coordinates are not supplied by the paper, so deterministic geometries are used and documented.

### Local efficiency benchmark

```matlab
results = benchmark_encryption(256, 3, 'results/benchmark');
```

The supplied paper states its hardware/software environment but does not provide a timing table in the article. This script reports only measurements from the current machine; it never invents a paper baseline.

## Paper-reported reference values

`src/analysis/paper_reference_values.m` stores published constants only for comparison. Experiment scripts do not overwrite local measurements with these values.

### NPCR and UACI

| Image | NPCR (%) | UACI (%) |
|---|---:|---:|
| Baboon | 99.6047 | 33.5251 |
| Male | 99.6147 | 33.4064 |
| Couple | 99.9109 | 33.4611 |

### Information entropy

| Image | Entropy (bits) |
|---|---:|
| Baboon | 7.9993 |
| Peppers | 7.9993 |
| Couple | 7.9994 |
| Boat | 7.9993 |

### Other reported properties

- Lyapunov exponents: approximately `[1.1029, 0.9655, 0.7720, 0.4469]`.
- Initial-condition sensitivity stated at `10^-17`.
- Claimed key-space estimate: approximately `2^1355`.
- Paper conclusion: information entropy is generally above `7.9993` for 512×512 images in its experiments.

These are **paper reference values**, not guaranteed outputs of this reconstruction when the original benchmark bytes and unspecified implementation details are unavailable.

## Configuration

All repository-level assumptions are centralized in [`config/default_config.m`](config/default_config.m):

| Field | Default | Meaning |
|---|---:|---|
| `initial_state` | `[0.1;0.2;0.3;0.4]` | Eq. (6) demonstration initial state |
| `sigma` | `1.0` | anti-controller parameter |
| `epsilon` | `1.0` | anti-controller parameter |
| `burn_in` | `1000` | reproduction choice; paper does not specify cipher transient length |
| `sequence_factor` | `4` | sequence-capacity choice for matrix/key extraction |
| `minimum_sequence_length` | `4096` | lower bound for generated samples |
| `zero_modulus_policy` | `'use256'` | guard for Eq. (8) zero modulus |
| `experiment_seed` | `20250415` | experiment sampling seed, not cipher key |
| `verify_bitwise_seed` | `true` | internal reconstructed-seed consistency check |
| `reconstruction_version` | `paper-reconstruction-v1` | pins the documented ambiguity resolutions |

Changing the reconstruction-sensitive fields can change the ciphertext and should be recorded with experiment results.

## Testing

Run:

```matlab
setup;
run_tests;
```

The bundled tests verify:

- fixed 4D-NDS matrix and deterministic state evolution;
- modular inverses for all odd residues modulo 256;
- sizes and oddness invariants of generated key material;
- a pinned deterministic `paper-reconstruction-v1` regression vector;
- exact encryption → decryption recovery for multiple image shapes;
- handling of intentionally corrupted ciphertext for robustness mode;
- NPCR/UACI and entropy helper correctness on known synthetic cases;
- expected adjacent-pixel correlation behavior on a ramp image.

### Validation status of this packaged release

MATLAB/Octave was not installed in the environment in which this repository was assembled. The project was therefore subjected to repository/static checks here, while runtime success is intentionally not claimed. `run_tests` is the first command a downstream user should execute in MATLAB. This limitation is documented rather than replaced with fabricated test output.

## Known limitations and reproducibility caveats

1. **No original source code was supplied.** All executable code is paper-derived reconstruction.
2. **Eq. (10), Eq. (14), Eq. (15)-(16), and Eq. (18) require operational interpretation.** See `docs/IMPLEMENTATION_NOTES.md` for the exact choices.
3. **The paper does not define a complete decryption/key-transport protocol.** The explicit `context` structure is a reproducibility mechanism added by this project.
4. **Exact benchmark-image bytes are unavailable.** Published Table 1-3 values cannot be fairly expected without the same input data and preprocessing.
5. **Transient length and several finite-sample chaos-analysis settings are absent from the paper.** Repository defaults are visible and recorded.
6. **The `10^-17` key-sensitivity demonstration is close to double-precision resolution.** Numerical behavior can depend on floating-point representation and runtime.
7. **The project is research code, not a reviewed production cryptosystem.** It provides no authenticated encryption, secure key exchange, or deployment guidance.

## What was reconstructed versus added

### Directly reconstructed from the paper

- 4D-NDS recurrence and parameters;
- SHA-256/plaintext-associated parameter mechanism;
- dynamic permutation concept;
- bitwise diffusion ingredients;
- row-column modular diffusion structure;
- final XOR confusion;
- the paper's named dynamical/security metrics and robustness tests.

### Added to make the project executable/reproducible

- explicit compatibility resolutions for non-executable printed formulas;
- mathematically derived decryption inverses;
- decryption context for plaintext-dependent state;
- configurable burn-in/sequence length where absent from the paper;
- generated demo image for data-independent smoke testing;
- regression tests, unified experiment runner, local benchmark, documentation, and open-source project files.

See [`docs/PROJECT_AUDIT.md`](docs/PROJECT_AUDIT.md) for the full classification.

## Outputs

Generated artifacts are written below `results/` and ignored by Git. Typical outputs include PNG images/plots and MATLAB `.mat` result structures. See [`results/README.md`](results/README.md).

No script writes into the source tree, and project paths are derived from each file's repository location rather than hard-coded user-specific absolute paths.

## Citation

Please cite the original research paper when using the algorithm or its experimental claims:

```bibtex
@article{liao2025lightweight4dnds,
  author  = {Yunlong Liao and Yiting Lin and Qiutong Li and Zheng Xing and Xiaochen Yuan},
  title   = {Lightweight Image Encryption Algorithm Using 4D-NDS: Compound Dynamic Diffusion and Single-Round Efficiency},
  journal = {IEEE Access},
  volume  = {13},
  year    = {2025},
  doi     = {10.1109/ACCESS.2025.3560686}
}
```

When publishing results from this repository, also state the reconstruction label (currently `paper-reconstruction-v1`) and the exact configuration/input image used so that deviations from an unpublished original implementation are not obscured.

## License

The reconstructed source code is packaged under the **Apache License 2.0** in `LICENSE`. This is a repository license suggestion for the reconstructed code and can be changed by the repository owner if another compatible licensing policy is required.

The included article is separately identified in `paper/README.md`; the paper itself states a **CC BY 4.0** license. Third-party input images remain subject to their own licenses and are not redistributed here.

## Release provenance note

Due to various factors, including personnel changes, laboratory relocation, and equipment damage, the version of the released source code may differ slightly from the version originally used in the experiments. Some parts of the code may originate from an early demonstration version or an intermediate version produced during iterative debugging and maintenance. Nevertheless, the core ideas, methodology, and principal implementation of the project remain consistent with those described in the corresponding research work.
