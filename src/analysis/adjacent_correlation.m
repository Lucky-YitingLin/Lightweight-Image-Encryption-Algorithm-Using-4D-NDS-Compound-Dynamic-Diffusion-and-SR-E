function [coefficient, x, y] = adjacent_correlation(image, direction, num_pairs, random_seed)
%ADJACENT_CORRELATION Correlation coefficient of adjacent pixel pairs.
%
% Paper mapping: Section IV-C-2, Eq. (21) and Figure 7.
%
% direction is one of 'horizontal', 'vertical', or 'diagonal'. The paper does
% not state its sampling count, so the caller must choose `num_pairs` and the
% experiment scripts record the seed. Sampling without replacement is not
% required for the coefficient; random positions are used for a compact plot.

validate_grayscale_uint8(image);
if nargin < 3 || isempty(num_pairs), num_pairs = 5000; end
if nargin < 4 || isempty(random_seed), random_seed = 20250415; end
[H, W] = size(image);

switch lower(direction)
    case 'horizontal'
        valid_h = H; valid_w = W - 1; dr = 0; dc = 1;
    case 'vertical'
        valid_h = H - 1; valid_w = W; dr = 1; dc = 0;
    case 'diagonal'
        valid_h = H - 1; valid_w = W - 1; dr = 1; dc = 1;
    otherwise
        error('direction must be horizontal, vertical, or diagonal.');
end
if valid_h < 1 || valid_w < 1
    error('Image is too small for the requested adjacency direction.');
end

old_state = rng;
cleanup = onCleanup(@() rng(old_state)); %#ok<NASGU>
rng(random_seed, 'twister');
rows = randi(valid_h, num_pairs, 1);
cols = randi(valid_w, num_pairs, 1);
idx1 = sub2ind([H, W], rows, cols);
idx2 = sub2ind([H, W], rows + dr, cols + dc);
x = double(image(idx1));
y = double(image(idx2));

mx = mean(x); my = mean(y);
dx = x - mx; dy = y - my;
den = sqrt(mean(dx.^2) * mean(dy.^2));
if den == 0
    coefficient = NaN;
else
    coefficient = mean(dx .* dy) / den;
end
end
