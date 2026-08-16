function image = make_demo_image(H, W)
%MAKE_DEMO_IMAGE Create a deterministic structured uint8 image for demos/tests.
%
% This generated image avoids redistributing third-party benchmark images.
% It intentionally contains gradients, smooth structure, and a checkerboard
% component so histogram/correlation changes are easy to observe.

if nargin < 1, H = 128; end
if nargin < 2, W = H; end
[y, x] = ndgrid(linspace(-1, 1, H), linspace(-1, 1, W));
radial = exp(-4 .* (x.^2 + y.^2));
wave = 0.5 + 0.5 .* sin(6*pi.*x) .* cos(4*pi.*y);
checker = mod(floor((x+1)*8) + floor((y+1)*8), 2);
value = 80 + 90.*radial + 45.*wave + 30.*checker;
image = uint8(min(max(round(value), 0), 255));
end
