function validate_grayscale_uint8(image)
%VALIDATE_GRAYSCALE_UINT8 Validate the image domain used by the paper model.
%
% The proposed formulas use a single H-by-W pixel matrix and all published
% figures/tables are presented for grayscale test images. The core functions
% therefore accept only a two-dimensional uint8 matrix. RGB-to-grayscale
% conversion, when desired, is an I/O adaptation performed by examples and
% is not claimed as part of the paper algorithm.

if ~isa(image, 'uint8') || ndims(image) ~= 2 || isempty(image)
    error('Core 4D-NDTD functions require a nonempty 2-D uint8 grayscale image.');
end
end
