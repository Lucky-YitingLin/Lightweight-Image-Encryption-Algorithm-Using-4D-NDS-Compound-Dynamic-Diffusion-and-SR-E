function gray = to_grayscale_uint8(image)
%TO_GRAYSCALE_UINT8 Convert common image arrays to a 2-D uint8 matrix.
%
% This is an example/input utility, not part of the paper's cipher. RGB data
% is converted using fixed luma weights without requiring Image Processing
% Toolbox. Existing 2-D uint8 images are returned unchanged.

if isa(image, 'uint8') && ndims(image) == 2
    gray = image;
    return;
end

if ndims(image) == 3 && size(image, 3) >= 3
    x = double(image(:, :, 1:3));
    gray_double = 0.2989 .* x(:, :, 1) + 0.5870 .* x(:, :, 2) + 0.1140 .* x(:, :, 3);
    gray = uint8(min(max(round(gray_double), 0), 255));
    return;
end

if ndims(image) == 2
    x = double(image);
    if max(x(:)) <= 1
        x = 255 .* x;
    end
    gray = uint8(min(max(round(x), 0), 255));
    return;
end

error('Unsupported image shape for grayscale conversion.');
end
