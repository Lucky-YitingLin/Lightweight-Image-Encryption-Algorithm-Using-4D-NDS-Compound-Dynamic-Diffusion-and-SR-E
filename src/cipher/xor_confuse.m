function output = xor_confuse(input_image, Kc)
%XOR_CONFUSE Apply/reverse the lightweight XOR confusion in Eq. (19).
%
% XOR is self-inverse, so the same function is used during encryption and
% decryption. Paper mapping: Section III-C, Eq. (19).

validate_grayscale_uint8(input_image);
if ~isequal(size(input_image), size(Kc))
    error('Kc must have the same dimensions as the image.');
end
output = bitxor(input_image, Kc);
end
