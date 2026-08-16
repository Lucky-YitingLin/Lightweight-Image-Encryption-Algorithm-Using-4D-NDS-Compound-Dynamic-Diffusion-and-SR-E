function cfg = default_config()
%DEFAULT_CONFIG Reproducible defaults for the 4D-NDTD research implementation.
%
% This configuration follows the parameter values explicitly stated in the
% paper where possible. Items not fully specified by the paper are collected
% here so that reproduction assumptions are visible and easy to change.
%
% Paper mapping:
%   Section II-A, Eq. (2)-(6): base 4D-NDS parameters.
%   Section II-B, Eq. (7)-(9): plaintext-related parameter perturbation.
%   Section III: sequence generation for the encryption material.
%
% Important: `reconstruction_version` identifies the documented operational
% interpretation used for ambiguous/typographically inconsistent equations.
% See docs/IMPLEMENTATION_NOTES.md before changing these options.

cfg.initial_state = [0.1; 0.2; 0.3; 0.4];
cfg.sigma = 1.0;
cfg.epsilon = 1.0;

% The paper does not report a transient-discard length. A 1000-step burn-in
% is used as a reproducible implementation choice.
cfg.burn_in = 1000;

% Sequence length is not specified in the paper. The implementation needs
% enough samples for two N-length diffusion streams and at least N odd
% modular multipliers for both x1 and x3. Four times the number of pixels is
% conservative while keeping the implementation straightforward.
cfg.sequence_factor = 4;
cfg.minimum_sequence_length = 4096;

% Eq. (8) uses N_{4i} as a modulus. A zero hash byte makes mod(a, 0)
% undefined. The default operational guard treats zero as modulus 256.
% Set to 'error' to reject such plaintexts instead.
cfg.zero_modulus_policy = 'use256';

% Reproducible seed used only by experiment scripts for sampling/attacks.
% It is not part of the cipher key.
cfg.experiment_seed = 20250415;

% The default decryptor verifies the reconstructed one-byte diffusion seed.
% Robustness experiments intentionally corrupt ciphertext and therefore set
% this flag to false so that decryption can continue for visual assessment.
cfg.verify_bitwise_seed = true;

% Documents the exact set of compatibility corrections used by the code.
cfg.reconstruction_version = 'paper-reconstruction-v1';
end
