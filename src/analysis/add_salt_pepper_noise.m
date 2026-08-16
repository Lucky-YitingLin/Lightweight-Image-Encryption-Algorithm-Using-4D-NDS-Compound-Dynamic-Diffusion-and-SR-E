function attacked = add_salt_pepper_noise(ciphertext, density, random_seed)
%ADD_SALT_PEPPER_NOISE Add salt-and-pepper corruption without toolboxes.
%
% Paper mapping: Section IV-F-2 and Figure 11 (1%, 5%, and 10% levels).
% `density` is the total fraction of corrupted pixels; half are set to 0 and
% half to 255 in expectation.

validate_grayscale_uint8(ciphertext);
if density < 0 || density > 1
    error('density must be in [0, 1].');
end
if nargin < 3, random_seed = 20250415; end
old_state = rng;
cleanup = onCleanup(@() rng(old_state)); %#ok<NASGU>
rng(random_seed, 'twister');

r = rand(size(ciphertext));
attacked = ciphertext;
attacked(r < density/2) = uint8(0);
attacked(r >= density/2 & r < density) = uint8(255);
end
