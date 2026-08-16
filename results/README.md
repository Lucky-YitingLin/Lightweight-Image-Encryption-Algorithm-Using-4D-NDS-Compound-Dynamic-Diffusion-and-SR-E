# Generated Results

Experiment outputs are written under this directory and are ignored by Git by default. Typical subdirectories are:

- `demo/` — round-trip example outputs.
- `chaos/` — phase plots, Lyapunov estimates, bifurcation scan, and 0-1 test.
- `security_metrics/` — encrypted image, histograms, correlation plot, entropy/correlation values.
- `plaintext_sensitivity/` — repeated one-pixel NPCR/UACI experiment.
- `key_sensitivity/` — `10^-17` initial-condition perturbation trajectory.
- `robustness/` — cropping and salt-and-pepper corruption/decryption examples.
- `benchmark/` — wall-clock measurements on the current machine only.

The repository never replaces computed numbers with paper values. Published values are stored separately in `src/analysis/paper_reference_values.m` only for comparison.
