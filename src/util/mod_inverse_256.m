function inv_value = mod_inverse_256(value)
%MOD_INVERSE_256 Multiplicative inverse of an odd uint8 value modulo 256.
%
% Values used for Da and Dc are forced odd by Eq. (15)-(16) so an inverse
% always exists. A persistent lookup avoids repeated extended-Euclid work in
% row/column decryption loops.

persistent inverse_table
if isempty(inverse_table)
    inverse_table = zeros(256, 1, 'uint16');
    for a = 1:2:255
        for b = 1:2:255
            if mod(a * b, 256) == 1
                inverse_table(a + 1) = uint16(b);
                break;
            end
        end
    end
end

v = double(value);
if any(mod(v(:), 2) ~= 1)
    error('Only odd values have a multiplicative inverse modulo 256.');
end
inv_value = double(inverse_table(v + 1));
end
