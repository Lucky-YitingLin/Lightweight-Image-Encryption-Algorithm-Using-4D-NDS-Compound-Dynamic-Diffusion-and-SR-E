function info = derive_plcs_from_digest(digest, H, W, cfg)
%DERIVE_PLCS_FROM_DIGEST Reconstruct plaintext-related parameters from a digest.
%
% This companion to derive_plcs_parameters is required for decryption:
% the paper associates chaotic parameters with the plaintext SHA-256 value,
% but does not specify a key-exchange protocol. The reproduction therefore
% carries the digest in an explicit decryption context.

bytes = uint8(digest(:).');
if numel(bytes) ~= 32
    error('SHA-256 digest must contain exactly 32 bytes.');
end
if H < 1 || W < 1
    error('H and W must be positive.');
end

n = zeros(1, 8);
for group = 1:8
    idx = 4*(group-1) + (1:4);
    xor_value = bitxor(bitxor(bytes(idx(1)), bytes(idx(2))), bytes(idx(3)));
    modulus = double(bytes(idx(4)));
    if modulus == 0
        switch lower(cfg.zero_modulus_policy)
            case 'use256'
                modulus = 256;
            case 'error'
                error(['Eq. (8) selected a zero hash byte as modulus. ' ...
                    'Set cfg.zero_modulus_policy=''use256'' for the documented guard.']);
            otherwise
                error('Unknown zero_modulus_policy: %s', cfg.zero_modulus_policy);
        end
    end
    n(group) = mod(double(xor_value), modulus) / double(H * W);
end

info = struct();
info.digest = bytes;
info.digest_hex = lower(reshape(dec2hex(bytes, 2).', 1, []));
info.n = n;
info.initial_state = double(cfg.initial_state(:)) + n(1:4).';
info.sigma = double(cfg.sigma) + n(5);
info.epsilon = double(cfg.epsilon) + n(6);
end
