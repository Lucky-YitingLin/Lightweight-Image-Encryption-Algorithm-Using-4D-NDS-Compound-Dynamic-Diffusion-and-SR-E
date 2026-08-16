function info = derive_plcs_parameters(plaintext, cfg)
%DERIVE_PLCS_PARAMETERS Derive plaintext-related 4D-NDS parameters from SHA-256.
%
% info = derive_plcs_parameters(plaintext, cfg)
%
% Paper mapping: Section II-B, Eq. (7)-(9).
%
% Operational interpretations documented in docs/IMPLEMENTATION_NOTES.md:
%   * the SHA-256 digest is split into 32 groups of two hexadecimal
%     characters (one byte each), despite the paper saying "2-bit" groups;
%   * each group of four bytes uses XOR of the first three bytes and the
%     fourth byte as the modulus, matching the printed Eq. (8) structure;
%   * a zero fourth byte is handled according to cfg.zero_modulus_policy;
%   * Eq. (9) is applied deterministically with n1..n6.
%
% SHA-256 serialization choice:
%   MATLAB column-major uint8 image bytes, i.e. plaintext(:). This choice is
%   explicit because the paper does not define image-byte serialization.

validate_grayscale_uint8(plaintext);
[H, W] = size(plaintext);
digest = sha256_bytes(plaintext(:));
info = derive_plcs_from_digest(digest, H, W, cfg);
end
