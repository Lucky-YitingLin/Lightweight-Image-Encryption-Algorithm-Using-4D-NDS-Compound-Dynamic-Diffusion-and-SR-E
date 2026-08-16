# Project Audit and Reconstruction Scope

## 1. Materials actually available

The repository reconstruction was started by inventorying the files supplied with the task. **Only the IEEE Access PDF was available. No original MATLAB source files, scripts, benchmark images, saved `.mat` results, configuration files, or historical repository metadata were supplied.**

Consequently, there is no defensible way to label any executable file in this repository as "cleaned original author code." All executable MATLAB code in the current tree is a **paper-derived reconstruction** written from the equations, captions, flowchart, and experimental descriptions in the supplied paper. This distinction is repeated in the main READMEs and implementation notes.

## 2. What is core to the proposed paper method

The proposed 4D-NDTD image cipher contains these paper-supported components:

1. The four-dimensional non-degenerate discrete system (4D-NDS), Eq. (2)-(6).
2. Plaintext-related chaotic-system parameter adjustment (PLCS) based on SHA-256, Eq. (7)-(9).
3. Dynamic row/column circular permutation, Eq. (10)-(11).
4. Dynamic bitwise diffusion, Eq. (12)-(14).
5. Dynamic row-column modular diffusion, Eq. (15)-(18).
6. Final lightweight XOR confusion, Eq. (19).
7. Security/dynamical analyses: Lyapunov spectrum, bifurcation diagram, Gottwald-Melbourne 0-1 test, NPCR/UACI, histogram, adjacent-pixel correlation, information entropy, key sensitivity, plaintext sensitivity, key-space discussion, cropping attack, and salt-and-pepper noise attack.

**DNA encoding/operations are not part of the proposed 4D-NDTD cipher.** DNA techniques occur in the related-work discussion of other papers, so adding a DNA module to this implementation would be an invention rather than a reproduction.

## 3. Missing information and paper inconsistencies

The paper is sufficient to reconstruct the architecture, but it is not a complete executable specification. The following issues materially affect an implementation.

| Paper location | Issue | Repository treatment |
|---|---|---|
| Eq. (7) prose | SHA-256 is described as being divided into "32 groups of 2-bit hexadecimal digits." A SHA-256 digest has 64 hex characters; the executable interpretation is 32 groups of **two hex characters / one byte**. | `derive_plcs_parameters.m` explicitly uses 32 digest bytes. |
| Eq. (8) | The fourth hash byte is used as a modulus. If that byte is zero, `mod(a,0)` is undefined. | `cfg.zero_modulus_policy='use256'` is a visible compatibility guard. It can be changed to `'error'`. |
| Eq. (9) surrounding prose | The text says six groups are selected randomly and also says the "first five" are fixed for demonstration, while the displayed formula clearly uses `n1..n6`. | Deterministically apply the displayed `n1..n6` formula. No undocumented randomness is introduced. |
| Eq. (10)-(11) | `sort(x1(...))` produces floating-point chaotic values, but these values are passed to MATLAB `circshift`, whose shift amounts must be integers. | Use the **sort indices** as integer shift controls. This is a paper-derived executability correction. |
| Eq. (12)-(14) | The printed recurrence for `sum(i)` is internally inconsistent, and Eq. (14) repeatedly displays `Kd2(1)` despite generating an entire `Kd2` stream. No inverse is supplied. | Use the minimal sequential reconstruction documented in `IMPLEMENTATION_NOTES.md`; return a one-byte seed in explicit decryption context. |
| Eq. (15)-(16) | Byte conversion omits an explicit `floor`; the displayed `Dc`/`Dd` reshape variables contain apparent copy/paste errors. | Floor before modular byte reduction, keep odd `Da`/`Dc`, and reshape each intended sequence into its own matrix. |
| Eq. (17)-(18) | Eq. (18) is described as row-column diffusion but prints dependence on `C3(i,j-1)` while advancing `i=2..H`; at `j=1` that is invalid and otherwise repeats horizontal dependence. | Interpret the second pass as top-to-bottom dependence on `C3(i-1,j)`. |
| Decryption | A separate inverse algorithm and a protocol for making the plaintext-associated hash available to the receiver are not specified. | Derive the exact mathematical inverse of the reconstructed forward stages and store the digest plus one-byte bitwise seed in an explicit `context` structure. |
| Chaos sequence preparation | No transient-discard length or exact finite sequence length is given. | Defaults are centralized in `config/default_config.m` and recorded by experiments. |
| Test images | Names are reported, but authoritative files, URLs, checksums, and precise encodings are not supplied. | Do not redistribute or substitute benchmark images. Accept user-provided images; generated demo images are clearly labeled non-paper data. |
| Lyapunov / 0-1 test settings | The paper reports results/plots but not every numerical setting needed for identical finite-sample traces. | Use documented standard numerical procedures and record sample counts/seeds. |
| Timing | The paper gives the MATLAB/hardware environment but no timing table in the supplied article. | Provide a local benchmark script only; never invent paper timing numbers. |

## 4. Classification of the final repository

### Paper-derived core reconstruction

- `src/chaos/` — Eq. (2)-(9), sequence/material preparation, dynamical-analysis utilities.
- `src/cipher/` — Eq. (10)-(19), forward cipher and derived inverse.
- `src/analysis/` — paper security metrics and attack helpers.

### Paper-derived experiment reconstruction

- `experiments/` — scripts corresponding to Figures 1, 3-11 and Tables 1-4 where data/settings permit.

### Reproducibility/support code added by this project

- `config/` — explicit defaults for values the paper leaves implicit.
- `examples/` — self-contained runnable examples.
- `tests/` and `run_tests.m` — reversibility and invariant checks.
- `docs/`, `setup.m`, `.gitignore`, `CITATION.cff`, `CONTRIBUTING.md`, `SECURITY.md` — open-source packaging and documentation.
- `data/` and `results/` — controlled input/output locations.

### Original-code cleanup status

There were **no source files to delete, move, rename, or refactor from an original implementation**, because none were supplied. No claim is made that the file names or function decomposition match an unreleased author repository.


## 5. External repository used as an organizational reference

The task suggested `https://github.com/Lucky-YitingLin/Cryptanalyzing-an-image-cipher-using-multiple-chaos-and-DNA-operations` as a reference for open-source organization and README style. Its separation of source, examples, tests, paper, and documentation was used only as a general packaging reference. Algorithm modules, file names, experiment scripts, and the absence of DNA operations in this repository were determined independently from the supplied 4D-NDS paper. No DNA-specific implementation was copied because it would not correspond to the proposed 4D-NDTD method.

## 6. Deletion/isolation policy

Because the starting material contained only the paper, there were no unrelated source files to remove. Generated experiment outputs, local `.mat` files, editor backups, user data, and caches are excluded through `.gitignore`. The paper is isolated under `paper/`; its licensing is documented separately.
