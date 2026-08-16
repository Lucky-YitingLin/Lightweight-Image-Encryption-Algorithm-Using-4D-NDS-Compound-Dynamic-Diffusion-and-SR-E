function permuted = dynamic_permute(plaintext, material)
%DYNAMIC_PERMUTE Apply the row/column circular shifts of Eq. (10)-(11).
%
% Paper mapping: Section III-A, Eq. (10)-(11).
%
% Compatibility note: the paper writes Kpr=sort(x1(...)) and then uses Kpr
% as a circshift distance. Sorted chaotic values are non-integer, so this
% implementation uses the permutation indices returned by sort, which are
% valid integer shifts. See docs/IMPLEMENTATION_NOTES.md.

validate_grayscale_uint8(plaintext);
[H, W] = size(plaintext);
permuted = plaintext;

for row = 1:H
    permuted(row, :) = circshift(permuted(row, :), [0, material.Kpr(row)]);
end
for col = 1:W
    permuted(:, col) = circshift(permuted(:, col), [material.Kpc(col), 0]);
end
end
