function bits = key_space_estimate()
%KEY_SPACE_ESTIMATE Return the paper's stated approximate key-space size.
%
% Paper mapping: Section IV-E and Table 4. The article states a precision of
% 10^-17 and an estimate approximately equal to 2^1355. This helper returns
% that reported bit figure rather than reinterpreting the unclear exponent
% notation in the prose.

bits = 1355;
end
