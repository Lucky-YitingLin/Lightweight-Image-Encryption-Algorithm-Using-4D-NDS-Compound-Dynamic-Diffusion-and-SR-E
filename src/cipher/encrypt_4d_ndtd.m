function [ciphertext, context, trace] = encrypt_4d_ndtd(plaintext, cfg)
%ENCRYPT_4D_NDTD Encrypt a grayscale image with the reconstructed 4D-NDTD flow.
%
% [ciphertext, context, trace] = encrypt_4d_ndtd(plaintext, cfg)
%
% Paper mapping: Figure 2 and the sequence
%   permutation -> diffusion -> diffusion -> confusion.
%
% Outputs
%   ciphertext - H-by-W uint8 encrypted image.
%   context    - explicit reproduction metadata required by decryption:
%                SHA-256 digest, one-byte bitwise diffusion seed, dimensions,
%                and reconstruction version. The paper does not define a
%                complete key/context transport protocol, so this repository
%                makes the dependency visible instead of hiding it.
%   trace      - optional intermediate images/material metadata useful for
%                auditing and experiments. Avoid storing trace in production.
%
% Security notice: this is research reproduction code, not a production
% cryptographic library or a security recommendation.

if nargin < 2 || isempty(cfg)
    cfg = default_config();
end
validate_grayscale_uint8(plaintext);
[H, W] = size(plaintext);

plcs = derive_plcs_parameters(plaintext, cfg);
material = generate_key_material(H, W, plcs, cfg);

C1 = dynamic_permute(plaintext, material);
[C2, bitwise_seed] = dynamic_bitwise_diffuse(C1, material);
C3 = row_column_diffuse(C2, material);
ciphertext = xor_confuse(C3, material.Kc);

context = struct();
context.digest = plcs.digest;
context.digest_hex = plcs.digest_hex;
context.bitwise_seed = bitwise_seed;
context.height = H;
context.width = W;
context.reconstruction_version = cfg.reconstruction_version;

if nargout >= 3
    trace = struct();
    trace.permuted = C1;
    trace.bitwise_diffused = C2;
    trace.row_column_diffused = C3;
    trace.plcs = plcs;
    trace.sequence_length = material.sequence_length;
else
    trace = [];
end
end
