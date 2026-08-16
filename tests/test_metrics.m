function test_metrics()
%TEST_METRICS Check NPCR/UACI, entropy, and correlation helper behavior.

A = uint8([0 0; 0 0]);
B = uint8([255 0; 0 0]);
[npcr, uaci] = npcr_uaci(A, B);
assert(abs(npcr - 25.0) < 1e-12);
assert(abs(uaci - 25.0) < 1e-12);
assert(abs(information_entropy_uint8(A)) < 1e-12);

uniform = uint8(reshape(repmat(0:255, 1, 4), 32, 32));
assert(abs(information_entropy_uint8(uniform) - 8.0) < 1e-12);

ramp = uint8(repmat(0:31, 32, 1));
[r, ~, ~] = adjacent_correlation(ramp, 'horizontal', 1000, 1);
assert(r > 0.9, 'Expected strong horizontal correlation in a ramp image.');
end
