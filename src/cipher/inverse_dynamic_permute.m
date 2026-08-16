function plaintext = inverse_dynamic_permute(permuted, material)
%INVERSE_DYNAMIC_PERMUTE Reverse the dynamic circular permutation.
%
% Encryption applies row shifts first and column shifts second. The inverse
% therefore reverses the column shifts first, then the row shifts.

validate_grayscale_uint8(permuted);
[H, W] = size(permuted);
plaintext = permuted;

for col = 1:W
    plaintext(:, col) = circshift(plaintext(:, col), [-material.Kpc(col), 0]);
end
for row = 1:H
    plaintext(row, :) = circshift(plaintext(row, :), [0, -material.Kpr(row)]);
end
end
