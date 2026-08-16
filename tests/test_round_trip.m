function test_round_trip()
%TEST_ROUND_TRIP Verify exact inversion for several grayscale image shapes.

cfg = default_config();
images = { ...
    make_demo_image(8, 8), ...
    make_demo_image(13, 17), ...
    uint8(reshape(mod(0:255, 256), 16, 16))};

for k = 1:numel(images)
    plain = images{k};
    [cipher, context] = encrypt_4d_ndtd(plain, cfg);
    recovered = decrypt_4d_ndtd(cipher, context, cfg);
    assert(isequal(plain, recovered), 'Round trip failed for case %d.', k);
    assert(~isequal(plain, cipher), 'Ciphertext unexpectedly equals plaintext.');
end

% A damaged ciphertext is rejected by the default internal consistency check.
plain = make_demo_image(8, 8);
[cipher, context] = encrypt_4d_ndtd(plain, cfg);
cipher(1) = bitxor(cipher(1), uint8(1));
rejected = false;
try
    decrypt_4d_ndtd(cipher, context, cfg);
catch
    rejected = true;
end
assert(rejected, 'Default decryption should reject an inconsistent seed check.');

% Robustness experiments may explicitly disable that non-authenticating check.
cfg.verify_bitwise_seed = false;
recovered_damaged = decrypt_4d_ndtd(cipher, context, cfg); %#ok<NASGU>
end
