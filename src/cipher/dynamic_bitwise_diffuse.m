function [diffused, seed] = dynamic_bitwise_diffuse(permuted, material)
%DYNAMIC_BITWISE_DIFFUSE Reconstructed single-pass bitwise diffusion layer.
%
% [diffused, seed] = dynamic_bitwise_diffuse(permuted, material)
%
% Paper mapping: Section III-B, Eq. (12)-(14).
%
% The printed Eq. (14) is internally inconsistent: its summation repeats
% sum(i-1), subtracts C1(1) for every position, and uses Kd2(1) even though an
% N-element Kd2 sequence is generated. No executable inverse is provided in
% the paper. This repository therefore uses a minimal, explicitly documented
% paper-derived reconstruction that preserves the stated ingredients:
%   1) Eq. (13)'s first-pixel checksum is represented modulo 256 as the sum of
%      all permuted plaintext pixels except the first;
%   2) the checksum state is updated once per position using the previously
%      processed plaintext pixel, making the layer sequentially invertible;
%   3) Kd2(i) is used at position i so the generated Kd2 stream is consumed.
%
% `seed` is one byte of decryption context. The paper does not specify how
% plaintext-derived state is conveyed to a decryptor; exposing it explicitly
% is preferable to silently inventing a key-exchange mechanism.
%
% The operation a dot-times b in Eq. (13) is mod(a+b,256).

validate_grayscale_uint8(permuted);
p = permuted(:);
N = numel(p);
if numel(material.Kd1) < N || numel(material.Kd2) < N
    error('Diffusion key streams are shorter than the image.');
end

if N == 1
    seed = uint8(0);
else
    seed = uint8(mod(sum(double(p(2:end))), 256));
end

out = zeros(N, 1, 'uint8');
sum_state = double(seed);
term2 = uint8(mod(sum_state + double(material.Kd2(1)), 256));
out(1) = bitxor(bitxor(p(1), material.Kd1(1)), term2);

for idx = 2:N
    % Paper-derived correction for the ambiguous sum(i) recurrence.
    sum_state = mod(sum_state - double(p(idx - 1)), 256);
    term1 = uint8(mod(double(p(idx - 1)) + double(material.Kd1(idx)), 256));
    term2 = uint8(mod(sum_state + double(material.Kd2(idx)), 256));
    out(idx) = bitxor(p(idx), bitxor(term1, term2));
end

diffused = reshape(out, size(permuted));
end
