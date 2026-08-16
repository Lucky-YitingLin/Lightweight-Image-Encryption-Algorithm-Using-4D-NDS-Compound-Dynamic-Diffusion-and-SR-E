function values = chaotic_to_byte(sequence, scale)
%CHAOTIC_TO_BYTE Quantize real chaotic samples to uint8 values in [0, 255].
%
% The paper uses expressions such as mod(floor(x*10^6), 256). This helper
% centralizes that convention and preserves MATLAB's positive modulo result.

values = uint8(mod(floor(double(sequence) .* double(scale)), 256));
end
