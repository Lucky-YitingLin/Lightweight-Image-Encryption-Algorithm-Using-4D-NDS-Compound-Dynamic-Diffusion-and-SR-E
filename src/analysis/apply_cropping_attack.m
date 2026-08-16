function attacked = apply_cropping_attack(ciphertext, shape, ratio)
%APPLY_CROPPING_ATTACK Replace a ciphertext region with zeros.
%
% Paper mapping: Section IV-F-1 and Figure 10.
%
% Supported shapes reproduce the qualitative attack geometries in Figure 10:
%   'left_strip'    - a vertical strip with the requested area ratio.
%   'center_square' - a centered square with approximately the requested area.
%
% The paper captions two examples as 12.5% and one as 25%, but does not give
% pixel coordinates. This helper makes the geometry deterministic.

validate_grayscale_uint8(ciphertext);
if ratio <= 0 || ratio >= 1
    error('ratio must be between 0 and 1.');
end
[H, W] = size(ciphertext);
attacked = ciphertext;

switch lower(shape)
    case 'left_strip'
        width = max(1, round(W * ratio));
        attacked(:, 1:width) = uint8(0);
    case 'center_square'
        side = max(1, round(sqrt(ratio * H * W)));
        side_h = min(side, H);
        side_w = min(side, W);
        r0 = floor((H - side_h)/2) + 1;
        c0 = floor((W - side_w)/2) + 1;
        attacked(r0:r0+side_h-1, c0:c0+side_w-1) = uint8(0);
    otherwise
        error('shape must be left_strip or center_square.');
end
end
