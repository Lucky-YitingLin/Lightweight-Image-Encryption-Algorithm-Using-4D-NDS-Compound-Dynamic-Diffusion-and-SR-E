function test_known_vector()
%TEST_KNOWN_VECTOR Pin paper-reconstruction-v1 to a deterministic small vector.
%
% The expected values were independently calculated from the documented
% reconstruction rules. This is a regression vector for this repository,
% not a test vector published by the paper or its authors.

cfg = default_config();
plain = uint8(reshape(0:15, 4, 4));
[cipher, context] = encrypt_4d_ndtd(plain, cfg);

expected_cipher = uint8([ ...
    169,  56,  81, 132; ...
     75, 238, 204, 161; ...
    116, 135, 253,  27; ...
    249,   6, 113,  33]);
expected_digest_hex = 'be45cb2605bf36bebde684841a28f0fd43c69850a3dce5fedba69928ee3a8991';

assert(isequal(cipher, expected_cipher), ...
    'Ciphertext changed for the pinned paper-reconstruction-v1 vector.');
assert(strcmp(context.digest_hex, expected_digest_hex), 'Unexpected SHA-256 digest.');
assert(context.bitwise_seed == uint8(107), 'Unexpected reconstructed diffusion seed.');
assert(isequal(decrypt_4d_ndtd(cipher, context, cfg), plain));
end
