function output = row_column_diffuse(input_image, material)
%ROW_COLUMN_DIFFUSE Apply the composite row/column modular diffusion.
%
% Paper mapping: Section III-B, Eq. (15)-(18).
%
% Stage 1 (Eq. 17) diffuses left-to-right within each row.
% Stage 2 is described as row-column diffusion. The printed Eq. (18) uses
% C3(i,j-1) while its index condition advances i=2..H, which would reference
% column zero when j=1 and simply repeat horizontal dependence. The
% operational correction used here is C3(i-1,j), i.e. top-to-bottom vertical
% diffusion. This is recorded explicitly in docs/IMPLEMENTATION_NOTES.md.

validate_grayscale_uint8(input_image);
[H, W] = size(input_image);

% First pass: horizontal recurrence of Eq. (17).
horizontal = zeros(H, W, 'uint8');
for row = 1:H
    horizontal(row, 1) = uint8(mod( ...
        double(input_image(row, 1)) * double(material.Da(row, 1)) + ...
        double(material.Db(row, 1)), 256));
    for col = 2:W
        horizontal(row, col) = uint8(mod( ...
            (double(input_image(row, col)) + double(horizontal(row, col-1))) * ...
            double(material.Da(row, col)) + double(material.Db(row, col)), 256));
    end
end

% Second pass: vertical recurrence reconstructed from Eq. (18).
output = zeros(H, W, 'uint8');
for col = 1:W
    output(1, col) = uint8(mod( ...
        double(horizontal(1, col)) * double(material.Dc(1, col)) + ...
        double(material.Dd(1, col)), 256));
    for row = 2:H
        output(row, col) = uint8(mod( ...
            (double(horizontal(row, col)) + double(output(row-1, col))) * ...
            double(material.Dc(row, col)) + double(material.Dd(row, col)), 256));
    end
end
end
