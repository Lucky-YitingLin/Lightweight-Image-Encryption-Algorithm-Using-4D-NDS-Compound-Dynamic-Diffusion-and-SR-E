function result = run_round_trip_demo()
%RUN_ROUND_TRIP_DEMO Minimal self-contained encryption/decryption example.
%
% The demo generates its own structured grayscale image, encrypts it, decrypts
% it, verifies exact reversibility, and writes three PNG files to results/demo.

setup;
cfg = default_config();
plaintext = make_demo_image(128, 128);
[ciphertext, context] = encrypt_4d_ndtd(plaintext, cfg);
recovered = decrypt_4d_ndtd(ciphertext, context, cfg);

assert(isequal(plaintext, recovered), 'Round-trip recovery failed.');

out_dir = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'results', 'demo');
if ~exist(out_dir, 'dir'), mkdir(out_dir); end
imwrite(plaintext, fullfile(out_dir, 'plaintext.png'));
imwrite(ciphertext, fullfile(out_dir, 'ciphertext.png'));
imwrite(recovered, fullfile(out_dir, 'recovered.png'));
save(fullfile(out_dir, 'decryption_context.mat'), 'context');

result = struct();
result.output_dir = out_dir;
result.entropy = information_entropy_uint8(ciphertext);
result.round_trip_ok = true;
fprintf('Round-trip OK. Cipher entropy: %.6f bits.\n', result.entropy);
end
