function input_image = inverse_row_column_diffuse(output, material)
%INVERSE_ROW_COLUMN_DIFFUSE Invert Eq. (17)-(18) modulo 256.
%
% Da and Dc are odd, so every multiplier has an inverse modulo 256. The
% inverse uses already-known *diffused* neighbors, mirroring the forward
% recurrence. All arithmetic is promoted to double before mod to avoid uint8
% saturation/underflow semantics.

validate_grayscale_uint8(output);
[H, W] = size(output);

% Undo reconstructed vertical Eq. (18).
horizontal = zeros(H, W, 'uint8');
for col = 1:W
    inv_dc = mod_inverse_256(material.Dc(1, col));
    horizontal(1, col) = uint8(mod( ...
        (double(output(1, col)) - double(material.Dd(1, col))) * inv_dc, 256));
    for row = 2:H
        inv_dc = mod_inverse_256(material.Dc(row, col));
        horizontal(row, col) = uint8(mod( ...
            (double(output(row, col)) - double(material.Dd(row, col))) * inv_dc - ...
            double(output(row-1, col)), 256));
    end
end

% Undo horizontal Eq. (17).
input_image = zeros(H, W, 'uint8');
for row = 1:H
    inv_da = mod_inverse_256(material.Da(row, 1));
    input_image(row, 1) = uint8(mod( ...
        (double(horizontal(row, 1)) - double(material.Db(row, 1))) * inv_da, 256));
    for col = 2:W
        inv_da = mod_inverse_256(material.Da(row, col));
        input_image(row, col) = uint8(mod( ...
            (double(horizontal(row, col)) - double(material.Db(row, col))) * inv_da - ...
            double(horizontal(row, col-1)), 256));
    end
end
end
