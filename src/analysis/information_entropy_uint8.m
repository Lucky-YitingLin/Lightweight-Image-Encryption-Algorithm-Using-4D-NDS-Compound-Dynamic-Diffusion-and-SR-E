function entropy_value = information_entropy_uint8(image)
%INFORMATION_ENTROPY_UINT8 Shannon entropy of an 8-bit grayscale image.
%
% Paper mapping: Section IV-C-3, Eq. (22).
% The theoretical maximum is 8 bits for a perfectly uniform 256-level image.

validate_grayscale_uint8(image);
counts = histcounts(double(image(:)), -0.5:1:255.5);
probability = counts / sum(counts);
probability = probability(probability > 0);
entropy_value = -sum(probability .* log2(probability));
end
