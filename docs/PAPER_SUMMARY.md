# Paper Summary: 4D-NDS / 4D-NDTD

## Research objective

The paper proposes a lightweight image-encryption architecture intended to combine a four-dimensional non-degenerate discrete hyperchaotic generator with dynamic permutation, a single-round composite diffusion stage, and a final XOR confusion step. The reported motivation is to obtain strong plaintext/key sensitivity while reducing the burden of repeated diffusion rounds.

## Algorithmic flow

The paper's Figure 2 can be summarized as:

```text
Plain image
  ├─ SHA-256 → PLCS → adjusted 4D-NDS parameters
  │                    └─ chaotic sequences x1,x2,x3,x4
  │                         └─ Kpr,Kpc,Kd1,Kd2,Da,Db,Dc,Dd,Kc
  └─ dynamic permutation
       └─ dynamic bitwise diffusion
            └─ dynamic row-column diffusion
                 └─ lightweight XOR confusion
                      └─ cipher image
```

The paper describes this as a `permutation - diffusion - diffusion - confusion` design.

## 4D-NDS

The 4D state is advanced with a fixed 4x4 linear matrix plus a bounded nonlinear anti-controller. The paper uses the base values `x1=0.1`, `x2=0.2`, `x3=0.3`, `x4=0.4`, `sigma=1`, `epsilon=1` for its dynamical demonstration.

The reported Lyapunov exponents are approximately:

```text
[1.1029, 0.9655, 0.7720, 0.4469]
```

All four are positive in the reported experiment.

## Plaintext-related chaotic system (PLCS)

A SHA-256 digest of the plaintext is split into byte-sized groups. Eight normalized perturbations `n1..n8` are formed; the displayed parameter-adjustment formula uses the first six to perturb the four initial states plus `sigma` and `epsilon`. This makes the generated chaotic material depend on the input image.

## Encryption stages

### Dynamic permutation

Chaotic sequence `x1` drives row and column circular shifts.

### Single-round composite dynamic diffusion

The composite stage has two parts:

1. **Dynamic bitwise diffusion**, driven by `Kd1` and `Kd2` from `x2`.
2. **Dynamic row-column modular diffusion**, driven by `Da,Db,Dc,Dd` derived from the four chaotic components.

The second part uses modular multiplication/addition and previous diffused values to propagate changes spatially.

### Lightweight XOR confusion

A byte matrix `Kc` derived from `x4` is XORed with the composite-diffusion output.

## Experiments reported by the paper

The supplied article states MATLAB R2022b on Windows 11, AMD Ryzen 7-7745HX integrated Radeon Graphics, and 16 GB RAM. It evaluates:

- Lyapunov exponents, bifurcation behavior, and Gottwald-Melbourne 0-1 test;
- NPCR and UACI under one-pixel plaintext changes;
- ciphertext histograms and adjacent-pixel correlation;
- information entropy;
- initial-condition/key sensitivity at `10^-17` precision;
- key-space magnitude;
- cropping robustness;
- salt-and-pepper noise robustness.

Published reference values are kept in `src/analysis/paper_reference_values.m` and are never substituted for locally computed values.
