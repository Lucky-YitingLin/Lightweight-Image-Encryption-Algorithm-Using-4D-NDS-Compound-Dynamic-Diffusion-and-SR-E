function [npcr, uaci] = npcr_uaci(image_a, image_b)
%NPCR_UACI Compute NPCR and UACI percentages between two uint8 images.
%
% Paper mapping: Section IV-B, Eq. (20).
%
% NPCR is the percentage of positions whose values differ. UACI is the mean
% absolute pixel difference normalized by 255, also reported as a percentage.

validate_grayscale_uint8(image_a);
validate_grayscale_uint8(image_b);
if ~isequal(size(image_a), size(image_b))
    error('Images must have identical dimensions for NPCR/UACI.');
end

N = numel(image_a);
npcr = 100 * nnz(image_a ~= image_b) / N;
uaci = 100 * mean(abs(double(image_a(:)) - double(image_b(:))) / 255);
end
