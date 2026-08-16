function permuted = inverse_dynamic_bitwise_diffuse(diffused, material, seed, verify_seed)
%INVERSE_DYNAMIC_BITWISE_DIFFUSE Reverse the reconstructed Eq. (12)-(14) layer.
%
% permuted = inverse_dynamic_bitwise_diffuse(diffused, material, seed, verify_seed)
% `verify_seed` defaults to true. Set it to false only for deliberate
% ciphertext-corruption experiments (cropping/noise) where a mismatch is
% expected and the goal is to inspect the degraded recovered image.
%
% This inverse exactly matches dynamic_bitwise_diffuse.m. `seed` is the
% one-byte checksum state returned during encryption. It is carried in the
% explicit decryption context because the paper does not define an inverse
% or a transport rule for plaintext-dependent state.

if nargin < 4, verify_seed = true; end
validate_grayscale_uint8(diffused);
c = diffused(:);
N = numel(c);
p = zeros(N, 1, 'uint8');

sum_state = double(uint8(seed));
term2 = uint8(mod(sum_state + double(material.Kd2(1)), 256));
p(1) = bitxor(bitxor(c(1), material.Kd1(1)), term2);

for idx = 2:N
    sum_state = mod(sum_state - double(p(idx - 1)), 256);
    term1 = uint8(mod(double(p(idx - 1)) + double(material.Kd1(idx)), 256));
    term2 = uint8(mod(sum_state + double(material.Kd2(idx)), 256));
    p(idx) = bitxor(c(idx), bitxor(term1, term2));
end

% Internal consistency check for the reconstructed checksum definition.
if N == 1
    expected_seed = uint8(0);
else
    expected_seed = uint8(mod(sum(double(p(2:end))), 256));
end
if verify_seed && expected_seed ~= uint8(seed)
    error(['Bitwise diffusion context is inconsistent with the recovered ' ...
        'intermediate image. The ciphertext/context may be corrupted.']);
end

permuted = reshape(p, size(diffused));
end
